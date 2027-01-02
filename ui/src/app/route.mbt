///|
#derive(Eq)
pub(all) enum Route {
  Menu
  Calendar(@contracts.CalendarDto)
}

///|
fn Route::key(self : Route) -> String {
  match self {
    Menu => "menu"
    Calendar(calendar) => calendar.id
  }
}

///|
/// the scene name for the route, used by the planet effect
fn Route::scene(self : Route) -> String {
  match self {
    Menu => "menu"
    Calendar(_) => "calendar"
  }
}
