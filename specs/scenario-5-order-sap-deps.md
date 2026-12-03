# Scenario 5: sales order BO on SAP standard objects (ABAP Cloud)

Self-contained: no dependency on ABAP-PRC or any other product. Purpose: measure how often an
agent gets SAP standard references wrong (field names of SAP views, released APIs, types) and
what that costs: on-stack via ARC-1 the system answers at once; off-stack via abapGit files the
error shows only at import. Unlike scenario 4, the views and the behavior are described, not
given as source: the agent writes them and must use the SAP objects correctly.

`<R>` is your run ID (e.g. `A31`), `<r>` the same in lower case. Replace it everywhere.
ABAP language version: **ABAP for Cloud Development** for all objects (on-stack: the target
package has it; off-stack: the installation descriptor). Only released SAP APIs may be used.

Composition tree: `Order` (root) → `Item`. Managed RAP BO, `strict ( 2 )`, no draft.

## Objects (15)

| Type | Names |
|---|---|
| TABL | `ZBM5<R>_ORD`, `ZBM5<R>_ITM` |
| DDLS (basic, I_) | `ZI_BM5<R>_ORDER`, `ZI_BM5<R>_ITEM` |
| DDLS (transactional, R_) | `ZR_BM5<R>_ORDER`, `ZR_BM5<R>_ITEM` |
| DDLS (projection, C_) | `ZC_BM5<R>_ORDER`, `ZC_BM5<R>_ITEM` |
| BDEF | `ZR_BM5<R>_ORDER` (managed), `ZC_BM5<R>_ORDER` (projection) |
| CLAS | `ZBP_R_BM5<R>_ORDER` (behavior pool) |
| DDLX | `ZC_BM5<R>_ORDER`, `ZC_BM5<R>_ITEM` |
| SRVD | `ZUI_BM5<R>_ORDER` |
| SRVB | `ZUI_BM5<R>_ORDER_O4` (OData V4 - UI, version 0001, published) |

Descriptions: "Benchmark5 <R>: order" / "Benchmark5 <R>: item" (tables, DDLS, DDLX),
"Benchmark5 <R>: orders" (BDEF, CLAS, SRVD, SRVB).

## 1 Tables

Transparent, delivery class A, data maintenance restricted, not extensible; keys `not null`.

`ZBM5<R>_ORD`: `client` abap.clnt (key), `order_uuid` sysuuid_x16 (key), `order_id` abap.char(10),
`customer` abap.char(10), `country` abap.char(3), `currency_code` abap.cuky, `total_amount`
abap.curr(15,2) (currency: `currency_code`), `order_date` abap.dats, `created_by`
abp_creation_user, `created_at` abp_creation_tstmpl, `last_changed_by` abp_lastchange_user,
`last_changed_at` abp_lastchange_tstmpl, `local_last_changed_at` abp_locinst_lastchange_tstmpl.

`ZBM5<R>_ITM`: `client` (key), `item_uuid` sysuuid_x16 (key), `order_uuid` sysuuid_x16,
`item_no` abap.numc(4), `product` abap.char(40), `quantity` abap.quan(13,3) (unit: `unit`),
`unit` abap.unit(3), `net_price` abap.curr(15,2) (currency: `currency_code`), `currency_code`
abap.cuky, `local_last_changed_at` abp_locinst_lastchange_tstmpl.

## 2 Basic views (I_)

View entities on the tables, all fields in UpperCamelCase (`order_uuid as OrderUuid`, ...).
`@AccessControl.authorizationCheck: #NOT_REQUIRED`.

- `ZI_BM5<R>_Order`: associations `_Customer` to `I_BusinessPartner` (on `customer`),
  `_Country` to `I_Country`, `_Currency` to `I_Currency`; expose them. Amount and currency
  semantics, admin-field semantics (`@Semantics.user.createdBy` etc.).
- `ZI_BM5<R>_Item`: associations `_Unit` to `I_UnitOfMeasure`, `_Currency` to `I_Currency`;
  expose them. Quantity/unit and amount/currency semantics.

## 3 Transactional views (R_)

- `ZR_BM5<R>_Order`: root view entity on `ZI_BM5<R>_Order`, `composition [0..*] of
  ZR_BM5<R>_Item as _Item`, all fields and the SAP associations of the I_ view.
- `ZR_BM5<R>_Item`: on `ZI_BM5<R>_Item`, `association to parent ZR_BM5<R>_Order as _Order`
  on the order UUID.

## 4 Projections (C_)

`provider contract transactional_query`, `@Metadata.allowExtensions: true`.

- `ZC_BM5<R>_Order`: all fields; plus the customer's name and the country's name as read-only
  text fields taken from the SAP associations (`CustomerName`, `CountryName`), linked as text
  elements of `Customer` / `Country`. Value helps: `Customer` from `I_BusinessPartnerVH`,
  `Country` from `I_CountryVH`, `CurrencyCode` from `I_CurrencyStdVH`. Composition redirected
  to `ZC_BM5<R>_Item`.
- `ZC_BM5<R>_Item`: all fields; value helps `Unit` from `I_UnitOfMeasureStdVH`, `CurrencyCode`
  from `I_CurrencyStdVH`; parent redirected to `ZC_BM5<R>_Order`.

## 5 Behavior

`ZR_BM5<R>_ORDER` (managed, `strict ( 2 )`, implementation in class `ZBP_R_BM5<R>_ORDER`
unique), persistent tables as above, lock master/dependent, `authorization master ( instance )`
with an implementation that grants everything, etag on `LocalLastChangedAt`, early numbering
off (UUIDs `numbering : managed`), field mappings for all fields.

- Order: `create; update; delete;` association `_Item { create; }`; fields `OrderUuid`,
  `TotalAmount`, `OrderDate` and the admin fields read-only.
  - Determination `setOrderDate` on modify `{ create; }`: sets `OrderDate` to today's date
    (released API, system time zone).
  - Validation `validateCurrency` on save `{ create; field CurrencyCode; }`: the currency must
    exist in `I_Currency`, otherwise a failed key and a reported message on `CurrencyCode`.
  - Validation `validateCustomer` on save `{ create; field Customer; }`: the customer must exist
    in `I_BusinessPartner`, same reaction.
- Item: `update; delete;` association `_Order;` `ItemUuid`, `OrderUuid` read-only.
  - Determination `calcTotal` on modify `{ create; field Quantity, NetPrice; }` (on the item):
    sets the order's `TotalAmount` to the sum of `Quantity * NetPrice` of all its items.

`ZC_BM5<R>_ORDER`: projection, `strict ( 2 )`, `use create; use update; use delete;`
`use association _Item { create; }`; item `use update; use delete; use association _Order;`.

## 6 UI and service

- DDLX: `@UI.headerInfo` (type name "Order"/"Item", title `OrderId` / `ItemNo`), facets for
  the order (identification + item table) and the item (identification); every field of the
  projection on `lineItem` and `identification` except the UUIDs.
- `ZUI_BM5<R>_ORDER`: exposes `ZC_BM5<R>_Order as Order` and `ZC_BM5<R>_Item as Item`.
- `ZUI_BM5<R>_ORDER_O4`: OData V4 - UI, version 0001, published.

## Done when

On-stack: all 15 objects active, inactive list empty, service binding published.
Off-stack: files written, local check clean, committed and pushed; then the installer pulls
and activates them. An activation error found at import counts as a fix cycle: the off-stack
agent gets the error text, fixes the files and pushes again.
