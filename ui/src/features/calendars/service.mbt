///|
fn[T] message(result : Result[T, @bridge.BridgeError]) -> Result[T, String] {
  result.map_err(error => {
    let BridgeError(text) = error
    text
  })
}

///|
fn load_calendars(emit : @cmd.Emit[Msg]) -> @cmd.Cmd {
  @cmd.attempt(result => emit(CalendarsLoaded(message(result))), () => {
    @bridge.invoke("list_calendars", Json::null())
  })
}

///|
fn load_milestones(
  month : @datetime.YearMonth,
  emit : @cmd.Emit[Msg],
) -> @cmd.Cmd {
  let request : @contracts.MilestoneRangeRequest = {
    calendar_id: "",
    from: month.date(1),
    to: month.date(month.days()),
  }
  @cmd.attempt(result => emit(MilestonesLoaded(message(result))), () => {
    @bridge.invoke("list_milestones", request)
  })
}

///|
/// Crea el calendario, o lo actualiza si el formulario está editando uno.
fn save_calendar(form : CalendarForm, emit : @cmd.Emit[Msg]) -> @cmd.Cmd {
  let calendar : @contracts.CalendarInput = {
    name: form.name,
    color: form.color,
    color_end: form.color_end,
    ends_on: if form.temporary {
      form.ends_on
    } else {
      ""
    },
  }
  @cmd.attempt(result => emit(Saved(message(result))), () => {
    if form.editing == "" {
      @bridge.invoke("create_calendar", calendar)
    } else {
      let request : @contracts.UpdateCalendarRequest = {
        id: form.editing,
        calendar,
      }
      @bridge.invoke("update_calendar", request)
    }
  })
}

///|
fn delete_calendar(id : String, emit : @cmd.Emit[Msg]) -> @cmd.Cmd {
  let request : @contracts.DeleteCalendarRequest = { id, }
  @cmd.attempt(result => emit(Deleted(id, message(result))), () => {
    let _ : Json = @bridge.invoke("delete_calendar", request)
  })
}
