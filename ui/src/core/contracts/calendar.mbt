//data structures for calendar and milestones as in contracts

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
  from : String
  to : String
}

///|
#derive(Eq, FromJson)
pub(all) struct MilestoneDto {
  id : String
  title : String
  description : String
  location : String
  color : String
  date : String
  time : String
}
