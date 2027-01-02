///|
pub(all) enum Msg {
  PreviousMonth
  NextMonth
  DaySelected(String)
  MilestoneOpened(@contracts.MilestoneDto)
  PanelClosed
  AddStarted
  MilestonesLoaded(
    @datetime.YearMonth,
    Result[Array[@contracts.MilestoneDto], String],
  )
  TitleChanged(String)
  DescriptionChanged(String)
  LocationChanged(String)
  ColorChanged(String)
  DateChanged(String)
  TimeChanged(String)
  Submitted
  Saved(Result[@contracts.MilestoneDto, String])
  EditStarted(@contracts.MilestoneDto)
  FormCancelled
  DeleteRequested(String)
  DeleteCancelled
  DeleteConfirmed(String)
  Deleted(String, Result[Unit, String])
}

///|
pub fn update(
  model : Model,
  msg : Msg,
  emit : @cmd.Emit[Msg],
) -> (Model, @cmd.Cmd) {
  let form = model.form
  match msg {
    PreviousMonth => show_month(model, model.month.previous(), emit)
    NextMonth => show_month(model, model.month.next(), emit)
    DaySelected(date) => (select_day(model, date), @cmd.none)
    MilestoneOpened(milestone) =>
      (
        {
          ..model,
          selected: milestone.date,
          panel: Detail(milestone.id),
          deleting: "",
          error: "",
        },
        @cmd.none,
      )
    PanelClosed =>
      (
        {
          ..model,
          panel: Closed,
          form: MilestoneForm::blank(model.selected, form.color),
          deleting: "",
          error: "",
        },
        @cmd.none,
      )
    AddStarted => (add_milestone(model), @cmd.none)
    // Una respuesta tardía de otro mes no debe pisar el mes visible.
    MilestonesLoaded(month, Ok(milestones)) =>
      if month == model.month {
        ({ ..model, milestones, }, @cmd.none)
      } else {
        (model, @cmd.none)
      }
    TitleChanged(title) => ({ ..model, form: { ..form, title, }, }, @cmd.none)
    DescriptionChanged(description) =>
      ({ ..model, form: { ..form, description, }, }, @cmd.none)
    LocationChanged(location) =>
      ({ ..model, form: { ..form, location, }, }, @cmd.none)
    ColorChanged(color) => ({ ..model, form: { ..form, color, }, }, @cmd.none)
    DateChanged(date) => ({ ..model, form: { ..form, date, }, }, @cmd.none)
    TimeChanged(time) => ({ ..model, form: { ..form, time, }, }, @cmd.none)
    Submitted =>
      if model.saving {
        (model, @cmd.none)
      } else if form.date == "" {
        ({ ..model, error: "La fecha es obligatoria", }, @cmd.none)
      } else {
        (
          { ..model, saving: true, error: "", },
          save_milestone(model.calendar.id, form, emit),
        )
      }
    // Va al día del hito guardado, que puede ser de otro mes.
    Saved(Ok(milestone)) => {
      let month = @datetime.YearMonth::from_iso(milestone.date).unwrap_or(
        model.month,
      )
      (
        {
          ..model,
          month,
          selected: milestone.date,
          // Se ve al momento; la recarga pone el orden definitivo.
          milestones: if month == model.month {
            [
              ..model.milestones.filter(other => other.id != milestone.id),
              milestone,
            ]
          } else {
            [milestone]
          },
          panel: Day,
          form: MilestoneForm::blank(milestone.date, milestone.color),
          deleting: "",
          saving: false,
        },
        load_milestones(model.calendar.id, month, emit),
      )
    }
    EditStarted(milestone) =>
      if model.saving {
        (model, @cmd.none)
      } else {
        (
          {
            ..model,
            form: MilestoneForm::edit(milestone),
            panel: Form,
            deleting: "",
            error: "",
          },
          @cmd.none,
        )
      }
    FormCancelled => {
      let model = {
        ..model,
        form: MilestoneForm::blank(model.selected, form.color),
        error: "",
      }
      let panel = if form.editing == "" {
        day_or_closed(model)
      } else {
        Detail(form.editing)
      }
      ({ ..model, panel, }, @cmd.none)
    }
    DeleteRequested(id) => ({ ..model, deleting: id, }, @cmd.none)
    DeleteCancelled => ({ ..model, deleting: "", }, @cmd.none)
    DeleteConfirmed(id) =>
      if model.saving {
        (model, @cmd.none)
      } else {
        ({ ..model, saving: true, error: "", }, delete_milestone(id, emit))
      }
    Deleted(id, Ok(_)) => {
      let model = {
        ..model,
        milestones: model.milestones.filter(milestone => milestone.id != id),
        deleting: "",
        saving: false,
      }
      ({ ..model, panel: day_or_closed(model), }, @cmd.none)
    }
    MilestonesLoaded(_, Err(error)) => ({ ..model, error, }, @cmd.none)
    Saved(Err(error)) | Deleted(_, Err(error)) =>
      ({ ..model, saving: false, error, }, @cmd.none)
  }
}

///|
/// Abre los hitos del día, o el formulario si todavía no tiene ninguno.
/// Con un hito a medio escribir, pulsar un día solo le cambia la fecha.
fn select_day(model : Model, date : String) -> Model {
  let model = { ..model, selected: date, deleting: "", error: "", }
  if model.panel == Form && model.form.in_progress() {
    { ..model, form: { ..model.form, date, }, }
  } else if model.milestones_on(date).is_empty() {
    add_milestone(model)
  } else {
    { ..model, panel: Day, }
  }
}

///|
fn add_milestone(model : Model) -> Model {
  {
    ..model,
    panel: Form,
    form: MilestoneForm::blank(model.selected, model.form.color),
    error: "",
  }
}

///|
fn day_or_closed(model : Model) -> Panel {
  if model.milestones_on(model.selected).is_empty() {
    Closed
  } else {
    Day
  }
}

///|
/// Cierra el panel, salvo que haya un hito a medio escribir.
fn show_month(
  model : Model,
  month : @datetime.YearMonth,
  emit : @cmd.Emit[Msg],
) -> (Model, @cmd.Cmd) {
  let panel = if model.panel == Form && model.form.in_progress() {
    Form
  } else {
    Closed
  }
  (
    { ..model, month, panel, milestones: [], deleting: "", error: "", },
    load_milestones(model.calendar.id, month, emit),
  )
}
