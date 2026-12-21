(
    Connection as record,
    optional options as record
) =>

    let
        table = "#lib(TransformRecordsToTable)"(
            "#lib(GetEmailLogs)"(Connection, options),
            [
                Only = {
                    "id", "message_id", "user_id", "sender_name", "email_from", "email_to", "subject",
                    "related_type", "related_type_label", "related_id", "status", "status_label",
                    "created_at", "delivered_at", "opened_at", "clicked_at", "bounced_at", "spam_at", "suppressed_at",
                    "bounce_type", "bounce_description", "send_error", "updated_at"
                }
            ]
        )
    in
        Table.TransformColumnTypes(table, {
            {"id", Int64.Type},
            {"user_id", Int64.Type},
            {"related_id", Int64.Type},
            {"created_at", type datetimezone},
            {"delivered_at", type datetimezone},
            {"opened_at", type datetimezone},
            {"clicked_at", type datetimezone},
            {"bounced_at", type datetimezone},
            {"spam_at", type datetimezone},
            {"suppressed_at", type datetimezone},
            {"updated_at", type datetimezone}
        })