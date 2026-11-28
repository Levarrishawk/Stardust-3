local shared = SharedStaticObjectTemplate:new {
    clientTemplateFileName = "object/static/vehicle/shared_coco_imperial_passenger_shuttle.iff"
}
ObjectTemplates:addClientTemplate(shared, "object/static/vehicle/shared_coco_imperial_passenger_shuttle.iff")
ObjectTemplates:addTemplate(shared:new {}, "object/static/vehicle/coco_imperial_passenger_shuttle.iff")
