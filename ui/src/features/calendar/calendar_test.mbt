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
let work : @contracts.CalendarDto = {
  id: "work",
  name: "Trabajo",
  color: "#8250df",
  color_end: "#2dd4bf",
  ends_on: "",
}

///|
fn milestone(id : String, date : String) -> @contracts.MilestoneDto {
  {
    id,
    calendar_id: "work",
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
  let model = @calendar.Model::new(work, "2027-01-05")
  let loaded = Ok([milestone("1", "2027-01-05")])
  let late = step(model, MilestonesLoaded(model.month.next(), loaded))
  assert_eq(late.milestones.length(), 0)
  let current = step(model, MilestonesLoaded(model.month, loaded))
  assert_eq(current.milestones_on("2027-01-05").length(), 1)
}

///|
test "las fechas se escriben en palabras" {
  assert_eq(@datetime.day_label("2027-01-04"), "4 de enero")
  assert_eq(@datetime.full_label("2027-01-04"), "Lunes 4 de enero de 2027")
  assert_eq(@datetime.full_label("2027-02-28"), "Domingo 28 de febrero de 2027")
  assert_eq(@datetime.day_label(""), "")
}

///|
fn with_milestone(item : @contracts.MilestoneDto) -> @calendar.Model {
  let model = @calendar.Model::new(work, "2027-01-05")
  step(model, MilestonesLoaded(model.month, Ok([item])))
}

///|
test "pulsar un día abre sus hitos, o el formulario si está vacío" {
  let model = with_milestone(milestone("1", "2027-01-05"))
  assert_true(model.panel is Closed)
  assert_true(step(model, DaySelected("2027-01-05")).panel is Day)
  let empty = step(model, DaySelected("2027-01-09"))
  assert_true(empty.panel is Form)
  assert_eq(empty.form.date, "2027-01-09")
  assert_true(step(empty, FormCancelled).panel is Closed)
}

///|
test "pulsar un hito lo muestra y cancelar su edición vuelve a él" {
  let item = milestone("1", "2027-01-05")
  let shown = step(with_milestone(item), MilestoneOpened(item))
  assert_true(shown.panel is Detail("1"))
  let editing = step(shown, EditStarted(item))
  assert_eq(editing.form.title, "Entrega")
  assert_true(step(editing, FormCancelled).panel is Detail("1"))
}

///|
test "con un hito a medio escribir, pulsar un día solo cambia su fecha" {
  let model = with_milestone(milestone("1", "2027-01-05"))
  let writing = step(
    step(model, DaySelected("2027-01-09")),
    TitleChanged("Viaje"),
  )
  let moved = step(writing, DaySelected("2027-01-05"))
  assert_true(moved.panel is Form)
  assert_eq(moved.form.title, "Viaje")
  assert_eq(moved.form.date, "2027-01-05")
  assert_true(step(moved, NextMonth).panel is Form)
  assert_true(step(model, NextMonth).panel is Closed)
}

///|
test "al guardar en otro mes, el calendario va a ese mes" {
  let model = @calendar.Model::new(work, "2027-01-05")
  let saved = step(model, Saved(Ok(milestone("1", "2027-03-02"))))
  assert_eq(saved.month.month, 3)
  assert_eq(saved.selected, "2027-03-02")
  assert_eq(saved.form.editing, "")
}

///|
test "eliminar el último hito del día cierra el panel" {
  let item = milestone("1", "2027-01-05")
  let model = step(with_milestone(item), MilestoneOpened(item))
  let model = step(model, Deleted("1", Ok(())))
  assert_eq(model.milestones.length(), 0)
  assert_true(model.panel is Closed)
}

///|
test "un hito nuevo empieza con el color de su calendario" {
  assert_eq(@calendar.Model::new(work, "2027-01-05").form.color, "#8250df")
}

///|
test "un color rápido no cuenta como personalizado" {
  assert_false(@components.is_custom_color("#d64545"))
  assert_true(@components.is_custom_color("#12ab9f"))
}
