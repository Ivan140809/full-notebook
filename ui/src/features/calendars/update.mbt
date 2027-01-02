///|
pub(all) enum Msg {
  CalendarsLoaded(Result[Array[@contracts.CalendarDto], String])
  MilestonesLoaded(Result[Array[@contracts.MilestoneDto], String])
  AddStarted
  EditStarted(@contracts.CalendarDto)
  FormClosed
  NameChanged(String)
  BlendChanged(String, String)
  TemporaryToggled
  EndChanged(String)
  Submitted
  Saved(Result[@contracts.CalendarDto, String])
  DeleteRequested
  DeleteCancelled
  DeleteConfirmed
  Deleted(String, Result[Unit, String])
}

///|
pub fn update(
  model : Model,
  msg : Msg,
  emit : @cmd.Emit[Msg],
) -> (Model, @cmd.Cmd) {
  match msg {
    CalendarsLoaded(Ok(calendars)) =>
      ({ ..model, calendars, loaded: true, }, @cmd.none)
    MilestonesLoaded(Ok(milestones)) => ({ ..model, milestones, }, @cmd.none)
    AddStarted =>
      (
        open_form(model, CalendarForm::blank(model.calendars.length())),
        @cmd.none,
      )
    EditStarted(calendar) =>
      (open_form(model, CalendarForm::edit(calendar)), @cmd.none)
    FormClosed => (close_form(model), @cmd.none)
    NameChanged(name) =>
      (edit_form(model, form => { ..form, name, }), @cmd.none)
    BlendChanged(color, color_end) =>
      (edit_form(model, form => { ..form, color, color_end, }), @cmd.none)
    TemporaryToggled =>
      (
        edit_form(model, form => {
          // WebKit dibuja una fecha vacía como si fuera hoy: se propone una real.
          let ends_on = if form.ends_on == "" {
            model.month.date(model.month.days())
          } else {
            form.ends_on
          }
          { ..form, temporary: !form.temporary, ends_on, }
        }),
        @cmd.none,
      )
    EndChanged(ends_on) =>
      (edit_form(model, form => { ..form, ends_on, }), @cmd.none)
    Submitted =>
      match model.form {
        Some(form) if !model.saving =>
          if form.temporary && form.ends_on == "" {
            (
              { ..model, error: "Elige el último día del calendario", },
              @cmd.none,
            )
          } else {
            ({ ..model, saving: true, error: "", }, save_calendar(form, emit))
          }
        _ => (model, @cmd.none)
      }
    Saved(Ok(calendar)) => {
      let known = model.calendars.iter().any(other => other.id == calendar.id)
      let calendars = if known {
        model.calendars.map(other => {
          if other.id == calendar.id {
            calendar
          } else {
            other
          }
        })
      } else {
        [..model.calendars, calendar]
      }
      (close_form({ ..model, calendars, saving: false, }), @cmd.none)
    }
    DeleteRequested => ({ ..model, deleting: true, }, @cmd.none)
    DeleteCancelled => ({ ..model, deleting: false, }, @cmd.none)
    DeleteConfirmed =>
      match model.form {
        Some(form) if !model.saving && form.editing != "" =>
          (
            { ..model, saving: true, error: "", },
            delete_calendar(form.editing, emit),
          )
        _ => (model, @cmd.none)
      }
    Deleted(id, Ok(_)) =>
      (
        close_form({
          ..model,
          calendars: model.calendars.filter(calendar => calendar.id != id),
          milestones: model.milestones.filter(item => item.calendar_id != id),
          saving: false,
        }),
        @cmd.none,
      )
    CalendarsLoaded(Err(error)) | MilestonesLoaded(Err(error)) =>
      ({ ..model, error, }, @cmd.none)
    Saved(Err(error)) | Deleted(_, Err(error)) =>
      ({ ..model, saving: false, error, }, @cmd.none)
  }
}

///|
/// No cambia de formulario mientras se está guardando otro.
fn open_form(model : Model, form : CalendarForm) -> Model {
  if model.saving {
    model
  } else {
    { ..model, form: Some(form), deleting: false, error: "", }
  }
}

///|
fn close_form(model : Model) -> Model {
  { ..model, form: None, deleting: false, error: "", }
}

///|
fn edit_form(model : Model, change : (CalendarForm) -> CalendarForm) -> Model {
  { ..model, form: model.form.map(change), }
}
