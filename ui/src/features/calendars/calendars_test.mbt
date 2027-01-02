///|
fn step(model : @calendars.Model, msg : @calendars.Msg) -> @calendars.Model {
  let (model, _) = @calendars.update(model, msg, Emit(_ => @cmd.none))
  model
}

///|
fn calendar(id : String, ends_on~ : String = "") -> @contracts.CalendarDto {
  { id, name: id, color: "#8b5cf6", color_end: "#2dd4bf", ends_on, }
}

///|
fn loaded(calendars : Array[@contracts.CalendarDto]) -> @calendars.Model {
  step(@calendars.Model::new("2027-01-05"), CalendarsLoaded(Ok(calendars)))
}

///|
test "un calendario nuevo propone otra mezcla y se añade al final" {
  let adding = step(loaded([calendar("a")]), AddStarted)
  guard adding.form is Some(form) else { fail("sin formulario") }
  assert_eq(form.color, @components.blends[1].1)
  let saved = step(adding, Saved(Ok(calendar("b"))))
  assert_true(saved.form is None)
  assert_eq(saved.calendars.map(item => item.id), ["a", "b"])
}

///|
test "editar reemplaza el calendario sin cambiarlo de sitio" {
  let model = loaded([calendar("a"), calendar("b")])
  let editing = step(model, EditStarted(calendar("a")))
  let renamed = { ..calendar("a"), name: "Horario", }
  let saved = step(editing, Saved(Ok(renamed)))
  assert_eq(saved.calendars.map(item => item.name), ["Horario", "b"])
}

///|
test "si falla al guardar, conserva lo escrito" {
  let model = step(step(loaded([]), AddStarted), NameChanged("Horario"))
  let failed = step(model, Saved(Err("Error")))
  assert_true(failed.form is Some({ name: "Horario", .. }))
  assert_eq(failed.error, "Error")
}

///|
test "un calendario temporal necesita su último día" {
  let model = step(step(loaded([]), AddStarted), TemporaryToggled)
  // Al activarlo se propone el fin de mes, así que ya se puede guardar.
  assert_true(step(model, Submitted).saving)
  let missing = step(step(model, EndChanged("")), Submitted)
  assert_false(missing.saving)
  assert_true(missing.error != "")
}

///|
test "los calendarios terminados van al final y su último día aún cuenta" {
  let model = loaded([
    calendar("terminado", ends_on="2027-01-04"),
    calendar("hoy", ends_on="2027-01-05"),
    calendar("fijo"),
  ])
  assert_eq(model.ordered().map(item => item.id), ["hoy", "fijo", "terminado"])
}

///|
test "eliminar quita el calendario y cierra el panel" {
  let model = loaded([calendar("a"), calendar("b")])
  let asking = step(step(model, EditStarted(calendar("a"))), DeleteRequested)
  assert_true(asking.deleting)
  let gone = step(asking, Deleted("a", Ok(())))
  assert_eq(gone.calendars.map(item => item.id), ["b"])
  assert_true(gone.form is None)
  assert_false(gone.deleting)
}
