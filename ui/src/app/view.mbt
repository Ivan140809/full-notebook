///|
#derive(Eq)
priv struct Model {
  route : Route
  flying : Bool
}

///|
priv enum Msg {
  Departed(Route)
  Arrived(Route)
}

///|
/// change in the model according to the message, and return any commands to run
fn update(model : Model, msg : Msg, emit : @cmd.Emit[Msg]) -> (Model, @cmd.Cmd) {
  match msg {
    Departed(_) if model.flying => (model, @cmd.none)
    Departed(next) =>
      (
        { ..model, flying: true, },
        @effects.fly(next.scene(), emit(Arrived(next))),
      )
    Arrived(route) => ({ route, flying: false, }, @cmd.none)
  }
}

///|
pub fn app() -> @rabbita.Val[@html.Html] {
  let (model, emit) = @rabbita.create_state(
    { route: Menu, flying: false, },
    update~,
  )
  model.switch_by(
    model => {
      match model.route {
        Menu =>
          @calendars.calendars(calendar => emit(Departed(Calendar(calendar))))
        Calendar(calendar) => @calendar.calendar(calendar, emit(Departed(Menu)))
      }
    },
    by=model => model.route.key(),
  )
}
