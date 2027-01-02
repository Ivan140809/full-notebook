///|
test "el mes empieza en el día de la semana correcto" {
  // 1 de enero de 2027: viernes. 1 de febrero de 2027: lunes.
  let january : @datetime.YearMonth = { year: 2027, month: 1, }
  assert_eq(january.leading_blanks(), 4)
  assert_eq(january.next().leading_blanks(), 0)
  assert_eq(january.previous().date(31), "2026-12-31")
  let leap : @datetime.YearMonth = { year: 2028, month: 2, }
  assert_eq(leap.days(), 29)
}

///|
fn milestone(id : String, date : String) -> @contracts.MilestoneDto {
  {
    id,
    title: "Entrega",
    description: "",
    location: "",
    color: "#d64545",
    date,
    time: "09:30",
  }
}

///|
fn step(model : @calendar.Model, msg : @calendar.Msg) -> @calendar.Model {
  let (model, _) = @calendar.update(model, msg, Emit(_ => @cmd.none))
  model
}

///|
test "ignora la respuesta tardía de otro mes" {
  let model = @calendar.Model::new("2027-01-05")
  let loaded = Ok([milestone("1", "2027-01-05")])
  let late = step(model, MilestonesLoaded(model.month.next(), loaded))
  assert_eq(late.milestones.length(), 0)
  let current = step(model, MilestonesLoaded(model.month, loaded))
  assert_eq(current.milestones_on("2027-01-05").length(), 1)
}

///|
test "mirar otro día no cambia la fecha del hito en edición" {
  let model = @calendar.Model::new("2027-01-05")
  assert_eq(step(model, DaySelected("2027-01-09")).form.date, "2027-01-09")
  let editing = step(model, EditStarted(milestone("1", "2027-01-05")))
  assert_eq(editing.form.title, "Entrega")
  let browsing = step(editing, DaySelected("2027-01-09"))
  assert_eq(browsing.selected, "2027-01-09")
  assert_eq(browsing.form.date, "2027-01-05")
  assert_eq(step(browsing, EditCancelled).form.date, "2027-01-09")
}

///|
test "al guardar en otro mes, el calendario va a ese mes" {
  let model = @calendar.Model::new("2027-01-05")
  let saved = step(model, Saved(Ok(milestone("1", "2027-03-02"))))
  assert_eq(saved.month.month, 3)
  assert_eq(saved.selected, "2027-03-02")
  assert_eq(saved.form.editing, "")
}

///|
test "eliminar quita el hito y cierra su edición" {
  let model = @calendar.Model::new("2027-01-05")
  let item = milestone("1", "2027-01-05")
  let model = step(model, MilestonesLoaded(model.month, Ok([item])))
  let model = step(model, EditStarted(item))
  let model = step(model, Deleted("1", Ok(())))
  assert_eq(model.milestones.length(), 0)
  assert_eq(model.form.editing, "")
}

///|
test "un color rápido no cuenta como personalizado" {
  let model = @calendar.Model::new("2027-01-05")
  assert_eq(step(model, MoreColorsToggled).more_colors, true)
  assert_eq(step(model, ColorChanged("#d64545")).form.has_custom_color(), false)
  assert_eq(step(model, ColorChanged("#12ab9f")).form.has_custom_color(), true)
}
