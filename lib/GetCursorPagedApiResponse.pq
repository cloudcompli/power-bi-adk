(
    callback as function,
    optional options as record
) =>

    /*
     * Walks a cursor-paged endpoint ({ has_more, data }) one page after another, passing the last
     * row's id as the next page's cursor. callback is (limit, startingAfter) => response, where
     * startingAfter is null for the first page.
     *
     * Options: RecordsPerQuery (default 1000) and MaxPages (default 500). Reaching MaxPages with more
     * rows still to read fails the refresh, as GetPagedApiResponse does; ErrorOnAdditionalRecords = false
     * returns the rows read so far instead.
     */

    let
        limit = if options <> null and Record.HasFields(options, "RecordsPerQuery") then options[RecordsPerQuery] else 1000,
        maxPages = if options <> null and Record.HasFields(options, "MaxPages") then options[MaxPages] else 500,
        errorAtMaxPages = not (options <> null and Record.HasFields(options, "ErrorOnAdditionalRecords") and options[ErrorOnAdditionalRecords] = false),
        rows = (response) => if Value.Is(response, type record) and Record.HasFields(response, "data") then response[data] else {},
        hasMore = (response) => Value.Is(response, type record) and Record.FieldOrDefault(response, "has_more", false) = true,
        pages = List.Generate(
            () => [ response = callback(limit, null), page = 1 ],
            (state) => state <> null,
            (state) =>
                if not hasMore(state[response]) or List.IsEmpty(rows(state[response])) then
                    null
                else if state[page] >= maxPages then
                    if errorAtMaxPages then
                        error "Maximum query limit reached for data set. Tighten filter options or use GetCursorPagedApiResponse directly with a larger MaxPages option."
                    else
                        null
                else
                    [ response = callback(limit, List.Last(rows(state[response]))[id]), page = state[page] + 1 ],
            (state) => rows(state[response])
        )
    in
        List.Combine(pages)