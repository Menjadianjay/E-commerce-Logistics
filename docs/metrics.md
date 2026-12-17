# Metrics glossary

How every number in this project is calculated. All counts are by order and seller which an order with several sellers counts once for each and only delivered orders with a delivery date are included.

## Core definitions

| Metric | Definition |
|---|---|
| Delivered order | Order status is delivered and the delivery date is known |
| Late order | Delivered on a later calendar day than the estimated delivery date |
| Late rate | Late orders divided by orders |
| Days late | Delivery date minus estimated date in days, 0 for on-time orders |
| Average days late | Total days late divided by late orders. On-time orders are not included |

## Worked examples

| What | Calculation | Result |
|---|---|---|
| Overall late rate | 6,547 / 97,811 | 6.69% |
| Alagoas (customer state) | 85 / 399 | 21.3% |
| Top seller (4a3ca931) | 172 / 1,772 | 9.7% |

## Seller scorecard (`seller_scorecard`)

| Metric | Definition |
|---|---|
| Order count | Delivered orders of the seller |
| Average dispatch days | Days from order approval to the seller handing the order to the carrier |
| Average review score | Mean of the order review scores, one review per order |
| Minimum orders | Sellers need at least 30 orders, so small samples do not distort the ranking |
| Rank | By number of late orders, highest first |
| Cumulative late share | Running total of late orders divided by all late orders of all sellers, including those below the minimum |

## Regions (`region_delay`)

| Metric | Definition |
|---|---|
| Late rate by state | By customer state |
| State pair | Seller state to customer state, for example SP to AL |
| Low sample | Fewer than 30 orders. Shown, but not reliable |

## Review score gap (`review_delay_gap`)

| Metric | Definition |
|---|---|
| One review per order | The most recently answered review. Creation date and review id break ties |
| Gap vs on-time | Average score of a segment minus the on-time average |
| Low score share | Share of reviews with 1 or 2 stars |
| Days late buckets | 1 day, 2-3, 4-7, 8-14 and 15+ days late |

## Dashboard (`dash_orders`)

- One row per order and seller, so the dashboard agrees with the scorecard.
- Product category is the category of the seller's first item in the order. Products without one show as `unknown`.
- Orders without a review are left out of the average review score.

## Headline values

Late rate 6.69% (6,547 of 97,811). 98 of 627 qualifying sellers cause the first 50% of late orders.