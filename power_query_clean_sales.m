// Power Query (M) script: load, clean and validate the Superstore PoS sales data.
// How to use (Excel): Data > Get Data > From Other Sources > Blank Query > Advanced Editor > paste this.
// How to use (Power BI): Home > Transform data > New Source > Blank Query > Advanced Editor > paste this.
// Change FilePath below to where superstore_sales_raw.csv is saved on your computer.

let
    FilePath = "C:\Projects\PoS-Sales-Analysis-Dashboard\superstore_sales_raw.csv",
    PricingTolerance = 0.20,
    DelayThresholdDays = 30,

    // 1. Load the raw extract
    Source = Csv.Document(File.Contents(FilePath), [Delimiter = ",", Encoding = 1252, QuoteStyle = QuoteStyle.Csv]),
    PromotedHeaders = Table.PromoteHeaders(Source, [PromoteAllScalars = true]),

    // 2. Set data types (dates are m/d/yyyy text in the source)
    Typed = Table.TransformColumnTypes(PromotedHeaders, {
        {"Row ID", Int64.Type}, {"Order ID", Int64.Type}, {"Order Quantity", Int64.Type},
        {"Sales", type number}, {"Discount", type number}, {"Profit", type number},
        {"Unit Price", type number}, {"Shipping Cost", type number}, {"Product Base Margin", type number}
    }),
    Dated = Table.TransformColumns(Typed, {
        {"Order Date", each Date.FromText(_, [Format = "M/d/yyyy", Culture = "en-US"]), type date},
        {"Ship Date", each Date.FromText(_, [Format = "M/d/yyyy", Culture = "en-US"]), type date}
    }),

    // 3. Condition text: trim spaces and fix known misspellings
    Trimmed = Table.TransformColumns(Dated, {
        {"Customer Name", Text.Trim, type text}, {"Province", Text.Trim, type text}, {"Region", Text.Trim, type text},
        {"Product Name", Text.Trim, type text}, {"Product Category", Text.Trim, type text}
    }),
    FixProvince = Table.ReplaceValue(Trimmed, "Saskachewan", "Saskatchewan", Replacer.ReplaceValue, {"Province"}),
    FixRegion = Table.ReplaceValue(FixProvince, "Prarie", "Prairie", Replacer.ReplaceValue, {"Region"}),

    // 4. Validation columns
    AddYear = Table.AddColumn(FixRegion, "Year", each Date.Year([Order Date]), Int64.Type),
    AddExpected = Table.AddColumn(AddYear, "Expected Sales",
        each Number.Round([Order Quantity] * [Unit Price] * (1 - [Discount]) + [Shipping Cost], 2), type number),
    AddVariance = Table.AddColumn(AddExpected, "Variance %",
        each if [Expected Sales] = 0 then 0 else Number.Round(([Sales] - [Expected Sales]) / [Expected Sales], 4), type number),
    AddPricingCheck = Table.AddColumn(AddVariance, "Pricing Check",
        each if Number.Abs([#"Variance %"]) > PricingTolerance then "Pricing variance" else null, type text),

    // Duplicate check: same product more than once on the same order
    DupCounts = Table.Group(AddPricingCheck, {"Order ID", "Product Name"}, {{"Line Count", each Table.RowCount(_), Int64.Type}}),
    Joined = Table.NestedJoin(AddPricingCheck, {"Order ID", "Product Name"}, DupCounts, {"Order ID", "Product Name"}, "Dup", JoinKind.LeftOuter),
    Expanded = Table.ExpandTableColumn(Joined, "Dup", {"Line Count"}),
    AddDupCheck = Table.AddColumn(Expanded, "Duplicate Check",
        each if [Line Count] > 1 then "Possible duplicate" else null, type text),

    AddShipDays = Table.AddColumn(AddDupCheck, "Ship Days", each Duration.Days([Ship Date] - [Order Date]), Int64.Type),
    AddShipCheck = Table.AddColumn(AddShipDays, "Shipping Check",
        each if [Ship Days] > DelayThresholdDays then "Delayed shipment" else null, type text),
    AddMarginCheck = Table.AddColumn(AddShipCheck, "Margin Check",
        each if [Product Base Margin] = null then "Missing base margin" else null, type text),
    AddPriorityGap = Table.AddColumn(AddMarginCheck, "Priority Gap",
        each if [Order Priority] = "Not Specified" then "Priority not specified" else null, type text),
    AddStatus = Table.AddColumn(AddPriorityGap, "Data Quality Status",
        each if List.NonNullCount({[Pricing Check], [Duplicate Check], [Shipping Check], [Margin Check]}) = 0
             then "OK" else "Exception", type text),
    Result = Table.RemoveColumns(AddStatus, {"Line Count"})
in
    Result
