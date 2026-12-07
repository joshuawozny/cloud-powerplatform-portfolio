let
    StartDate = #date(2024, 1, 1),
    EndDate = Date.From(DateTime.LocalNow()),
    SelectedColumns = {
        "unique_key",
        "created_date",
        "closed_date",
        "agency",
        "agency_name",
        "complaint_type",
        "descriptor",
        "status",
        "borough",
        "city",
        "latitude",
        "longitude",
        "resolution_description",
        "open_data_channel_type"
    },
    WhereClause =
        "created_date >= '" & Date.ToText(StartDate, "yyyy-MM-dd") & "T00:00:00'" &
        " AND created_date < '" & Date.ToText(Date.AddDays(EndDate, 1), "yyyy-MM-dd") & "T00:00:00'" &
        " AND borough IS NOT NULL",
    Response = Json.Document(
        Web.Contents(
            "https://data.cityofnewyork.us",
            [
                RelativePath = "resource/erm2-nwe9.json",
                Query = [
                    #"$select" = Text.Combine(SelectedColumns, ","),
                    #"$where" = WhereClause,
                    #"$order" = "created_date DESC",
                    #"$limit" = "50000"
                ],
                Headers = [Accept = "application/json"]
            ]
        )
    ),
    Records = Table.FromRecords(Response, SelectedColumns, MissingField.UseNull),
    TypedColumns = Table.TransformColumnTypes(
        Records,
        {
            {"unique_key", Int64.Type},
            {"created_date", type datetime},
            {"closed_date", type nullable datetime},
            {"agency", type text},
            {"agency_name", type text},
            {"complaint_type", type text},
            {"descriptor", type nullable text},
            {"status", type text},
            {"borough", type text},
            {"city", type nullable text},
            {"latitude", type nullable number},
            {"longitude", type nullable number},
            {"resolution_description", type nullable text},
            {"open_data_channel_type", type nullable text}
        },
        "en-US"
    )
in
    TypedColumns
