(
    Connection as record,
    optional options as record
) =>

    let

        pagedApiResponseOptions = "#lib(Record_SelectFieldsWhereExists)"(options, "#lib(GetCursorPagedApiResponse_OptionNames)"),
        // The endpoint reads a time without a zone on the tenant's clock, and one with a zone as given.
        queryValue = (value) =>
            if Value.Is(value, type logical) then (if value then "1" else "0")
            else if Value.Is(value, type date) then Date.ToText(value, "yyyy-MM-dd", "en-US")
            else if Value.Is(value, type datetimezone) then DateTimeZone.ToText(DateTimeZone.ToUtc(value), "yyyy-MM-dd'T'HH:mm:ss'Z'", "en-US")
            else if Value.Is(value, type datetime) then DateTime.ToText(value, "yyyy-MM-dd'T'HH:mm:ss", "en-US")
            else "#lib(Text_FromAny)"(value, [Separator=","]),
        query = "#lib(Record_MapFields)"(
            "#lib(Record_SelectFieldsWhereExists)"(options, "#lib(GetEmailLogs_QueryOptionNames)"),
            queryValue
        )

    in

        "#lib(GetCursorPagedApiResponse)"(
            (limit, startingAfter) => "#lib(GetApiResponse)"(
                Connection,
                "v2/communications/email-log",
                [
                    Query = Record.Combine({
                        query,
                        [ limit = Number.ToText(limit) ],
                        if startingAfter = null then [] else [ starting_after = Number.ToText(startingAfter) ]
                    })
                ]
            ),
            pagedApiResponseOptions
        )