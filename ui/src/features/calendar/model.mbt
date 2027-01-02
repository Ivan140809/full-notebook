///|
#derive(Eq)
pub(all) struct MilestoneForm {
  /// Id del hito que se edita; vacío si es uno nuevo.
  editing : String
  title : String
  description : String
  location : String
  color : String
  date : String
  time : String
}

///|
/// Lo que muestra el panel que se abre junto al calendario.
#derive(Eq)
pub(all) enum Panel {
  Closed
  /// Los hitos del día elegido.
  Day
  /// Un hito, por su id.
  Detail(String)
  Form
}

///|
#derive(Eq)
pub(all) struct Model {
  calendar : @contracts.CalendarDto
  today : String
  month : @datetime.YearMonth
  selected : String
  milestones : Array[@contracts.MilestoneDto]
  form : MilestoneForm
  panel : Panel
  /// Id del hito que espera confirmación para eliminarse.
  deleting : String
  saving : Bool
  error : String
}

///|
fn MilestoneForm::blank(date : String, color : String) -> MilestoneForm {
  {
    editing: "",
    title: "",
    description: "",
    location: "",
    color,
    date,
    time: "",
  }
}

///|
fn MilestoneForm::edit(milestone : @contracts.MilestoneDto) -> MilestoneForm {
  {
    editing: milestone.id,
    title: milestone.title,
    description: milestone.description,
    location: milestone.location,
    color: milestone.color,
    date: milestone.date,
    time: milestone.time,
  }
}

///|
pub fn Model::new(calendar : @contracts.CalendarDto, today : String) -> Model {
  {
    calendar,
    today,
    month: @datetime.YearMonth::from_iso(today).unwrap_or({
      year: 2027,
      month: 1,
    }),
    selected: today,
    milestones: [],
    form: MilestoneForm::blank(today, calendar.color),
    panel: Closed,
    deleting: "",
    saving: false,
    error: "",
  }
}

///|
pub fn Model::milestones_on(
  self : Model,
  date : String,
) -> Array[@contracts.MilestoneDto] {
  self.milestones.filter(milestone => milestone.date == date)
}

///|
/// Hay algo escrito que se perdería al salir del formulario.
fn MilestoneForm::in_progress(self : MilestoneForm) -> Bool {
  self.editing != "" ||
  self.title != "" ||
  self.description != "" ||
  self.location != ""
}
