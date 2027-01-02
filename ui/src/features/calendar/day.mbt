///|
using @html {h2, li, p, section, ul}

///|
fn day_detail(model : Model, emit : @cmd.Emit[Msg]) -> Html {
  let milestones = model.milestones_on(model.selected)
  section(class="milestones", [
    h2("Hitos del \{model.selected}"),
    if milestones.is_empty() {
      p(class="muted", "No hay hitos este día.")
    } else {
      ul(
        class="milestones",
        milestones.map(milestone => milestone_item(model, milestone, emit)),
      )
    },
  ])
}

///|
fn milestone_item(
  model : Model,
  milestone : @contracts.MilestoneDto,
  emit : @cmd.Emit[Msg],
) -> Html {
  let time = if milestone.time == "" { "Todo el día" } else { milestone.time }
  let detail = if milestone.location == "" {
    time
  } else {
    "\{time}, \{milestone.location}"
  }
  li(class="milestone", style=["border-left-color: \{milestone.color}"], [
    p(class="milestone-title", milestone.title),
    p(class="muted", detail),
    p(class="milestone-description", milestone.description),
    if model.deleting == milestone.id {
      div(class="actions", [
        span("¿Eliminar este hito?"),
        action(
          "Eliminar",
          "button button-danger",
          model,
          emit(DeleteConfirmed(milestone.id)),
        ),
        action("Cancelar", "button", model, emit(DeleteCancelled)),
      ])
    } else {
      div(class="actions", [
        action("Editar", "button", model, emit(EditStarted(milestone))),
        action("Eliminar", "button", model, emit(DeleteRequested(milestone.id))),
      ])
    },
  ])
}

///|
fn action(
  text : String,
  class : String,
  model : Model,
  on_click : @cmd.Cmd,
) -> Html {
  button(class~, type_="button", disabled=model.saving, on_click~, text)
}
