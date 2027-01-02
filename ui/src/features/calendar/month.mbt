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
  div(class="month", cells)
}

///|
fn day_cell(model : Model, day : Int32, emit : @cmd.Emit[Msg]) -> Html {
  let date = model.month.date(day)
  let milestones = model.milestones_on(date)
  let selected = date == model.selected
  let class = "day" +
    (if date == model.today { " day-today" } else { "" }) +
    (if selected { " day-selected" } else { "" })
  button(
    class~,
    type_="button",
    on_click=emit(DaySelected(date)),
    attrs=@html.Attrs::build()
      .aria_label("\{date}, hitos: \{milestones.length()}")
      .aria_pressed(selected.to_string()),
    [
      span(class="day-number", day.to_string()),
      span(class="day-dots", milestones.map(milestone => dot(milestone.color))),
    ],
  )
}

///|
fn dot(color : String) -> Html {
  span(class="dot", style=["background: \{color}"], "")
}
