(
    Connection as record,
    optional options as record
) =>

    let

        pagedApiResponseOptions = "#lib(Record_SelectFieldsWhereExists)"(options, "#lib(GetCursorPagedApiResponse_OptionNames)"),
        query = "#lib(Record_MapFields)"(
            "#lib(Record_SelectFieldsWhereExists)"(options, "#lib(GetEmailLogs_QueryOptionNames)"),
            (value) => if Value.Is(value, type logical) then (if value then "1" else "0") else "#lib(Text_FromAny)"(value, [Separator=","])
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