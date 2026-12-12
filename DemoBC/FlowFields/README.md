# CalcFields vs. SetAutoCalcFields (AL)

This Business Central 26 learning example compares two ways of calculating a **FlowField**, using the standard Customer table's `Balance (LCY)`.

## What is a FlowField?

A FlowField represents a calculated value based on other records. `Balance (LCY)` is not a regular stored balance value on the Customer record; it is calculated from relevant ledger data. You usually need to calculate it before using its value in AL.

## What's the difference?

| `CalcFields` | `SetAutoCalcFields` |
| --- | --- |
| Calculates the specified FlowField when you call it. | Registers specified FlowFields to be calculated as records are retrieved. |
| Useful when calculating a field on a particular record or only when needed. | Convenient when reading the same FlowField for every record in a result set. |
| In this example, called inside a `FindSet` loop. | In this example, called once **before** `FindSet`. |

Neither method updates the underlying data. Neither one is guaranteed to be faster in all scenarios; benchmark with realistic data and filters. For aggregations over a large customer population, consider whether the desired result can be obtained without iterating every customer.

## Example file

[CalcFieldsVsSetAutoCalcFields.al](CalcFieldsVsSetAutoCalcFields.al)

- Adds **Compare CalcFields and SetAutoCalcFields** under **Processing** on the Customer List.
- Reads the currently selected customer's **Country/Region Code**.
- Iterates customers with the same country filter twice, once for each method.
- Displays the number of matching customers and the total **Balance (LCY)** from each method.
- Does not insert, modify or delete records.

A blank Country/Region Code is treated as a filter for customers with a blank country code, not as 'all customers'. The result depends on your sandbox data and any relevant FlowFilters.

## How to run

1. Open the repository's AL project in VS Code and download symbols for the BC 26 instance specified in `app.json`.
2. Compile and publish the extension to a **sandbox or development instance**.
3. Open **Customer List**, select a customer, and choose **Processing > Compare CalcFields and SetAutoCalcFields**.
4. Compare the customer counts and totals. They should match if the underlying data is unchanged between the two passes.

> The two implementations run sequentially, so this is a functional demonstration, **not** a controlled performance benchmark. The code is not yet verified by compilation or sandbox execution.

## Official Microsoft Learn references

- [Record.CalcFields](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-calcfields-method)
- [Record.SetAutoCalcFields](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-setautocalcfields-method)
- [Field calculation methods](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-calcfields-calcsums-fielderror-fieldname-init-testfield-and-validate-methods)
