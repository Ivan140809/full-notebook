///|
using @html {type Html, button, div, span}

///|
fn month_grid(model : Model, emit : @cmd.Emit[Msg]) -> Html {
  let cells : Array[Html] = []
  for name in ["Lun", "Mar", "Mié", "Jue", "Vie", "Sáb", "Dom"] {
    cells.push(div(class="weekday", name))
  }
  for _ in 0..<model.month.leading_blanks() {
    cells.push(div(""))
  }
  for day in 1..<=model.month.days() {
    cells.push(day_cell(model, day, emit))
  }
  let turn = if model.month.month % 2 == 0 { "month-even" } else { "month-odd" }
  div(class="month \{turn}", cells)
}

///|
/// Hitos con título que caben en un día; el resto se resume en "N más".
const MAX_VISIBLE : Int32 = 2

///|
fn day_cell(model : Model, day : Int32, emit : @cmd.Emit[Msg]) -> Html {
  let date = model.month.date(day)
  let milestones = model.milestones_on(date)
  let selected = date == model.selected && model.panel != Closed
  let class = "day" +
    (if date == model.today { " day-today" } else { "" }) +
    (if selected { " day-selected" } else { "" })
  let hidden = milestones.length() - MAX_VISIBLE
  // El botón del número cubre toda la casilla; los hitos quedan por encima.
  div(class~, [
    button(
      class="day-number",
      type_="button",
      on_click=emit(DaySelected(date)),
      attrs=@html.Attrs::build()
        .aria_label(
          "\{@datetime.day_label(date)}, hitos: \{milestones.length()}",
        )
        .aria_pressed(selected.to_string()),
      day.to_string(),
    ),
    div(
      class="day-milestones",
      [
        ..milestones
        .iter()
        .take(MAX_VISIBLE)
        .map(milestone => chip(milestone, emit))
        .to_array(),
        if hidden > 0 {
          span(class="day-more", "\{hidden} más")
        } else {
          span("")
        },
      ],
    ),
  ])
}

///|
fn chip(milestone : @contracts.MilestoneDto, emit : @cmd.Emit[Msg]) -> Html {
  button(
    class="chip",
    type_="button",
    title=milestone.title,
    style=["--tone: \{milestone.color}"],
    on_click=emit(MilestoneOpened(milestone)),
    milestone.title,
  )
}
