///|
pub(all) enum Msg {
  PreviousMonth
  NextMonth
  DaySelected(String)
  MilestonesLoaded(
    @datetime.YearMonth,
    Result[Array[@contracts.MilestoneDto], String],
  )
  TitleChanged(String)
  DescriptionChanged(String)
  LocationChanged(String)
  ColorChanged(String)
  MoreColorsToggled
  DateChanged(String)
  TimeChanged(String)
  Submitted
  Saved(Result[@contracts.MilestoneDto, String])
  EditStarted(@contracts.MilestoneDto)
  EditCancelled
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
    MoreColorsToggled =>
      ({ ..model, more_colors: !model.more_colors, }, @cmd.none)
    DateChanged(date) => ({ ..model, form: { ..form, date, }, }, @cmd.none)
    TimeChanged(time) => ({ ..model, form: { ..form, time, }, }, @cmd.none)
    Submitted =>
      if model.saving {
        (model, @cmd.none)
      } else if form.date == "" {
        ({ ..model, error: "La fecha es obligatoria", }, @cmd.none)
      } else {
        ({ ..model, saving: true, error: "", }, save_milestone(form, emit))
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
          milestones: if month == model.month {
            model.milestones
          } else {
            []
          },
          form: MilestoneForm::blank(milestone.date, milestone.color),
          deleting: "",
          saving: false,
        },
        load_milestones(month, emit),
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
            deleting: "",
            error: "",
          },
          @cmd.none,
        )
      }
    EditCancelled =>
      (
        {
          ..model,
          form: MilestoneForm::blank(model.selected, form.color),
          error: "",
        },
        @cmd.none,
      )
    DeleteRequested(id) => ({ ..model, deleting: id, }, @cmd.none)
    DeleteCancelled => ({ ..model, deleting: "", }, @cmd.none)
    DeleteConfirmed(id) =>
      if model.saving {
        (model, @cmd.none)
      } else {
        ({ ..model, saving: true, error: "", }, delete_milestone(id, emit))
      }
    Deleted(id, Ok(_)) =>
      (
        {
          ..model,
          milestones: model.milestones.filter(milestone => milestone.id != id),
          form: if form.editing == id {
            MilestoneForm::blank(model.selected, form.color)
          } else {
            form
          },
          deleting: "",
          saving: false,
        },
        @cmd.none,
      )
    MilestonesLoaded(_, Err(error)) => ({ ..model, error, }, @cmd.none)
    Saved(Err(error)) | Deleted(_, Err(error)) =>
      ({ ..model, saving: false, error, }, @cmd.none)
  }
}

///|
/// Un hito nuevo toma el día elegido; uno en edición conserva su fecha.
fn select_day(model : Model, date : String) -> Model {
  {
    ..model,
    selected: date,
    deleting: "",
    form: if model.form.editing == "" {
      { ..model.form, date, }
    } else {
      model.form
    },
  }
}

///|
fn show_month(
  model : Model,
  month : @datetime.YearMonth,
  emit : @cmd.Emit[Msg],
) -> (Model, @cmd.Cmd) {
  (
    { ..select_day(model, month.date(1)), month, milestones: [], error: "", },
    load_milestones(month, emit),
  )
}
