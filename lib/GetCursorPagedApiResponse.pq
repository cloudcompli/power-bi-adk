(
    callback as function,
    optional options as record
) =>

    /*
     * Walks a cursor-paged endpoint ({ has_more, data }) one page after another, passing the last
     * row's id as the next page's cursor. callback is (limit, startingAfter) => response, where
     * startingAfter is null for the first page.
     *
     * Options: RecordsPerQuery (default 1000) and MaxPages (default 500). Reaching MaxPages returns
     * the rows read so far rather than failing the refresh.
     */

    let
        limit = if options <> null and Record.HasFields(options, "RecordsPerQuery") then options[RecordsPerQuery] else 1000,
        maxPages = if options <> null and Record.HasFields(options, "MaxPages") then options[MaxPages] else 500,
        rows = (response) => if Value.Is(response, type record) and Record.HasFields(response, "data") then response[data] else {},
        hasMore = (response) => Value.Is(response, type record) and Record.FieldOrDefault(response, "has_more", false) = true,
        pages = List.Generate(
            () => [ response = callback(limit, null), page = 1 ],
            (state) => state <> null,
            (state) =>
                if state[page] >= maxPages or not hasMore(state[response]) or List.IsEmpty(rows(state[response])) then
                    null
                else
                    [ response = callback(limit, List.Last(rows(state[response]))[id]), page = state[page] + 1 ],
            (state) => rows(state[response])
        )
    in
        List.Combine(pages)