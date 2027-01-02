///|
#derive(Eq)
pub(all) struct CalendarForm {
  /// Id del calendario que se edita; vacío si es uno nuevo.
  editing : String
  name : String
  color : String
  color_end : String
  temporary : Bool
  /// Último día, si es temporal.
  ends_on : String
}

///|
#derive(Eq)
pub(all) struct Model {
  today : String
  month : @datetime.YearMonth
  calendars : Array[@contracts.CalendarDto]
  /// Hitos del mes de todos los calendarios.
  milestones : Array[@contracts.MilestoneDto]
  /// Ya se sabe si hay calendarios o no.
  loaded : Bool
  /// Formulario abierto, si lo hay.
  form : CalendarForm?
  /// Se pidió eliminar y falta confirmarlo.
  deleting : Bool
  saving : Bool
  error : String
}

///|
pub fn Model::new(today : String) -> Model {
  {
    today,
    month: @datetime.YearMonth::from_iso(today).unwrap_or({
      year: 2027,
      month: 1,
    }),
    calendars: [],
    milestones: [],
    loaded: false,
    form: None,
    deleting: false,
    saving: false,
    error: "",
  }
}

///|
/// Cada calendario nuevo propone una mezcla distinta a la del anterior.
fn CalendarForm::blank(count : Int32) -> CalendarForm {
  let (_, color, color_end) = @components.blends[count %
    @components.blends.length()]
  { editing: "", name: "", color, color_end, temporary: false, ends_on: "", }
}

///|
fn CalendarForm::edit(calendar : @contracts.CalendarDto) -> CalendarForm {
  {
    editing: calendar.id,
    name: calendar.name,
    color: calendar.color,
    color_end: calendar.color_end,
    temporary: calendar.ends_on != "",
    ends_on: calendar.ends_on,
  }
}

///|
pub fn Model::milestones_of(
  self : Model,
  calendar : @contracts.CalendarDto,
) -> Array[@contracts.MilestoneDto] {
  self.milestones.filter(milestone => milestone.calendar_id == calendar.id)
}

///|
/// Un calendario temporal termina al pasar su último día. No se borra solo.
pub fn Model::has_ended(
  self : Model,
  calendar : @contracts.CalendarDto,
) -> Bool {
  calendar.ends_on != "" && calendar.ends_on < self.today
}

///|
/// Los calendarios terminados van al final.
pub fn Model::ordered(self : Model) -> Array[@contracts.CalendarDto] {
  [
    ..self.calendars.filter(calendar => !self.has_ended(calendar)),
    ..self.calendars.filter(calendar => self.has_ended(calendar)),
  ]
}
