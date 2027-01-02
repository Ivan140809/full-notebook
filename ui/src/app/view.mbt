///|
pub fn app() -> @rabbita.Val[@html.Html] {
  let (route, go) = @rabbita.create_pure_state(Route::Menu, update=(
    _,
    next : Route,
  ) => next)
  route.switch_by(
    route => {
      match route {
        Menu => @calendars.calendars(calendar => go(Calendar(calendar)))
        Calendar(calendar) => @calendar.calendar(calendar, go(Menu))
      }
    },
    by=Route::key,
  )
}
