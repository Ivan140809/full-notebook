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
