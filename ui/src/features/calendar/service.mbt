///|
fn[T] message(result : Result[T, @bridge.BridgeError]) -> Result[T, String] {
  result.map_err(error => {
    let BridgeError(text) = error
    text
  })
}

///|
fn load_milestones(
  calendar_id : String,
  month : @datetime.YearMonth,
  emit : @cmd.Emit[Msg],
) -> @cmd.Cmd {
  let request : @contracts.MilestoneRangeRequest = {
    calendar_id,
    from: month.date(1),
    to: month.date(month.days()),
  }
  @cmd.attempt(result => emit(MilestonesLoaded(month, message(result))), () => {
    @bridge.invoke("list_milestones", request)
  })
}

///|
/// Crea el hito, o lo actualiza si el formulario está editando uno.
fn save_milestone(
  calendar_id : String,
  form : MilestoneForm,
  emit : @cmd.Emit[Msg],
) -> @cmd.Cmd {
  let milestone : @contracts.MilestoneInput = {
    title: form.title,
    description: form.description,
    location: form.location,
    color: form.color,
    date: form.date,
    time: form.time,
  }
  @cmd.attempt(result => emit(Saved(message(result))), () => {
    if form.editing == "" {
      let request : @contracts.CreateMilestoneRequest = {
        calendar_id,
        milestone,
      }
      @bridge.invoke("create_milestone", request)
    } else {
      let request : @contracts.UpdateMilestoneRequest = {
        id: form.editing,
        milestone,
      }
      @bridge.invoke("update_milestone", request)
    }
  })
}

///|
fn delete_milestone(id : String, emit : @cmd.Emit[Msg]) -> @cmd.Cmd {
  let request : @contracts.DeleteMilestoneRequest = { id, }
  @cmd.attempt(result => emit(Deleted(id, message(result))), () => {
    let _ : Json = @bridge.invoke("delete_milestone", request)
  })
}
