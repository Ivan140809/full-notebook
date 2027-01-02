//data structures for calendar and milestones as in contracts

///|
#derive(ToJson)
pub(all) struct CalendarInput {
  name : String
  color : String
  color_end : String
  /// AAAA-MM-DD, vacío si el calendario es permanente.
  ends_on : String
}

///|
#derive(ToJson)
pub(all) struct UpdateCalendarRequest {
  id : String
  calendar : CalendarInput
}

///|
#derive(ToJson)
pub(all) struct DeleteCalendarRequest {
  id : String
}

///|
#derive(Eq, FromJson)
pub(all) struct CalendarDto {
  id : String
  name : String
  color : String
  color_end : String
  /// AAAA-MM-DD, vacío si el calendario es permanente.
  ends_on : String
}

///|
#derive(ToJson)
pub(all) struct CreateMilestoneRequest {
  calendar_id : String
  milestone : MilestoneInput
}

///|
/// `date` es AAAA-MM-DD; `time` es HH:MM o vacío si dura todo el día.
#derive(ToJson)
pub(all) struct MilestoneInput {
  title : String
  description : String
  location : String
  color : String
  date : String
  time : String
}

///|
#derive(ToJson)
pub(all) struct UpdateMilestoneRequest {
  id : String
  milestone : MilestoneInput
}

///|
#derive(ToJson)
pub(all) struct DeleteMilestoneRequest {
  id : String
}

///|
#derive(ToJson)
pub(all) struct MilestoneRangeRequest {
  /// Vacío para traer los hitos de todos los calendarios.
  calendar_id : String
  from : String
  to : String
}

///|
#derive(Eq, FromJson)
pub(all) struct MilestoneDto {
  id : String
  calendar_id : String
  title : String
  description : String
  location : String
  color : String
  date : String
  time : String
}
