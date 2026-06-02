# SQL Server 2014 JSON Handling Guide
## Native Alternatives to JSON_VALUE, JSON_QUERY, OPENJSON, and ISJSON

SQL Server 2014 does not feature native JSON integration (introduced in SQL Server 2016). In order to store, validate, and retrieve JSON-formatted properties (e.g. `Catalog.Products.JSONAttributes`) without relying on `ISJSON`, `JSON_VALUE`, `JSON_QUERY`, or `OPENJSON`, you must utilize SQL Server 2014 compatible alternatives.

This guide outlines the three primary strategies: **Pattern-Based Constraints**, **T-SQL String Parsing**, and **Application-Tier Delegation**.

---

## 1. JSON Validation Alternative (Replacing `ISJSON`)

To ensure standard string storage contains a JSON format structure without using `ISJSON`, apply a native table `CHECK` constraint validating that strings are formatted as JSON objects `{...}` or arrays `[...]`.

### T-SQL Implementation
```sql
ALTER TABLE Catalog.Products
ADD CONSTRAINT CK_Products_JSONAttributes CHECK (
    JSONAttributes IS NULL OR 
    (
        LEFT(LTRIM(JSONAttributes), 1) IN ('{', '[') AND 
        RIGHT(RTRIM(JSONAttributes), 1) IN ('}', ']')
    )
);
```

---

## 2. JSON Scalar Extraction Alternative (Replacing `JSON_VALUE`)

To retrieve specific key values (e.g. `{"color": "Red"}`) from stored text without using `JSON_VALUE`, we can create a SQL Server 2014 compatible **Scalar-Valued User-Defined Function (UDF)** using basic T-SQL string functions (`CHARINDEX`, `PATINDEX`, and `SUBSTRING`).

### T-SQL Implementation (Key-Value Finder UDF)
```sql
CREATE FUNCTION Catalog.fn_GetJSONValue (
    @JsonString NVARCHAR(MAX),
    @Key NVARCHAR(100)
)
RETURNS NVARCHAR(MAX)
AS
BEGIN
    IF @JsonString IS NULL OR @Key IS NULL RETURN NULL;

    DECLARE @SearchKey NVARCHAR(120) = '"' + @Key + '"';
    DECLARE @KeyIndex INT = CHARINDEX(@SearchKey, @JsonString);
    IF @KeyIndex = 0 RETURN NULL;

    -- Advance index past the key name and quotes
    DECLARE @StartIndex INT = @KeyIndex + LEN(@SearchKey);
    
    -- Seek past the colon and whitespace
    SET @StartIndex = CHARINDEX(':', @JsonString, @StartIndex);
    IF @StartIndex = 0 RETURN NULL;
    SET @StartIndex = @StartIndex + 1;

    -- Clean leading spaces
    WHILE SUBSTRING(@JsonString, @StartIndex, 1) = ' ' 
        SET @StartIndex = @StartIndex + 1;

    DECLARE @Value NVARCHAR(MAX) = '';
    DECLARE @CurrentChar NCHAR(1) = SUBSTRING(@JsonString, @StartIndex, 1);

    -- Case A: Extract string values wrapped in double quotes
    IF @CurrentChar = '"'
    BEGIN
        SET @StartIndex = @StartIndex + 1;
        DECLARE @EndQuoteIndex INT = CHARINDEX('"', @JsonString, @StartIndex);
        IF @EndQuoteIndex = 0 RETURN NULL;
        SET @Value = SUBSTRING(@JsonString, @StartIndex, @EndQuoteIndex - @StartIndex);
    END
    -- Case B: Extract numeric or boolean values (terminated by comma, brace, or bracket)
    ELSE
    BEGIN
        DECLARE @EndIndex INT = @StartIndex;
        WHILE @EndIndex <= LEN(@JsonString)
        BEGIN
            DECLARE @Char NCHAR(1) = SUBSTRING(@JsonString, @EndIndex, 1);
            IF @Char IN (',', '}', ']') BREAK;
            SET @EndIndex = @EndIndex + 1;
        END
        SET @Value = LTRIM(RTRIM(SUBSTRING(@JsonString, @StartIndex, @EndIndex - @StartIndex)));
    END

    RETURN @Value;
END;
GO
```

### Usage Example
```sql
SELECT 
    ProductName,
    Price,
    Catalog.fn_GetJSONValue(JSONAttributes, 'color') AS ProductColor
FROM Catalog.Products;
```

---

## 3. JSON Object Extraction Alternative (Replacing `JSON_QUERY`)

To extract a sub-object or sub-array (e.g. nested lists) without using `JSON_QUERY`, write a T-SQL function that identifies the index of the matching key and matches opening/closing braces (`{}` or `[]`) to extract the complete nested block.

### T-SQL Implementation (Nested Block Finder UDF)
```sql
CREATE FUNCTION Catalog.fn_GetJSONObject (
    @JsonString NVARCHAR(MAX),
    @Key NVARCHAR(100)
)
RETURNS NVARCHAR(MAX)
AS
BEGIN
    IF @JsonString IS NULL OR @Key IS NULL RETURN NULL;

    DECLARE @SearchKey NVARCHAR(120) = '"' + @Key + '"';
    DECLARE @KeyIndex INT = CHARINDEX(@SearchKey, @JsonString);
    IF @KeyIndex = 0 RETURN NULL;

    DECLARE @StartIndex INT = @KeyIndex + LEN(@SearchKey);
    SET @StartIndex = CHARINDEX(':', @JsonString, @StartIndex);
    IF @StartIndex = 0 RETURN NULL;
    SET @StartIndex = @StartIndex + 1;

    -- Seek to start of JSON object or array
    WHILE @StartIndex <= LEN(@JsonString)
    BEGIN
        DECLARE @Char NCHAR(1) = SUBSTRING(@JsonString, @StartIndex, 1);
        IF @Char IN ('{', '[') BREAK;
        SET @StartIndex = @StartIndex + 1;
    END
    IF @StartIndex > LEN(@JsonString) RETURN NULL;

    DECLARE @OpenChar NCHAR(1) = SUBSTRING(@JsonString, @StartIndex, 1);
    DECLARE @CloseChar NCHAR(1) = CASE WHEN @OpenChar = '{' THEN '}' ELSE ']' END;

    -- Match brace depth to find full object boundaries
    DECLARE @Index INT = @StartIndex + 1;
    DECLARE @Depth INT = 1;
    
    WHILE @Index <= LEN(@JsonString) AND @Depth > 0
    BEGIN
        DECLARE @Current NCHAR(1) = SUBSTRING(@JsonString, @Index, 1);
        IF @Current = @OpenChar SET @Depth = @Depth + 1;
        IF @Current = @CloseChar SET @Depth = @Depth - 1;
        SET @Index = @Index + 1;
    END

    RETURN SUBSTRING(@JsonString, @StartIndex, @Index - @StartIndex);
END;
GO
```

---

## 4. Querying & Shredding JSON Alternative (Replacing `OPENJSON`)

To unpack multiple elements of a JSON array into relational database columns without using `OPENJSON`, you have two primary options:

### Option A: T-SQL XML Conversion (Database Native)
Convert JSON arrays to XML format using character replacement, then query the structural layout using standard SQL Server XML methods (`nodes()`, `value()`).

```sql
-- Convert standard list string [{"id":1,"val":"A"},{"id":2,"val":"B"}] into XML nodes:
-- <row><id>1</id><val>A</val></row><row><id>2</id><val>B</val></row>
-- This can be handled using REPLACE functions or parsed via intermediate procedures.

-- Example Query Pattern on XML:
DECLARE @xml XML = N'<rows><row><id>1</id><val>A</val></row><row><id>2</id><val>B</val></row></rows>';
SELECT
    T.c.value('(id)[1]', 'INT') AS ItemID,
    T.c.value('(val)[1]', 'VARCHAR(50)') AS ItemVal
FROM @xml.nodes('/rows/row') AS T(c);
```

### Option B: Application-Tier Parsing (Node.js / JavaScript)
Since the tech stack includes **Node.js/Express.js**, the most efficient architecture is to retrieve JSON columns as raw strings, parse them inside the application tier, and query them.

#### Express.js API Implementation
```javascript
// Retrieve raw products containing JSONAttributes strings
app.get('/api/products', async (req, res) => {
    try {
        const pool = await sql.connect(config);
        const result = await pool.request().query('SELECT ProductID, ProductName, JSONAttributes FROM Catalog.Products');
        
        const products = result.recordset.map(product => {
            return {
                ...product,
                // Safe JSON parsing inside Node.js
                Attributes: product.JSONAttributes ? JSON.parse(product.JSONAttributes) : null
            };
        });
        
        res.json(products);
    } catch (err) {
        res.status(500).send(err.message);
    }
});
```
*Benefits*: Shifts JSON parsing overhead away from SQL Server 2014 CPU cycles to the scalable application tier.
