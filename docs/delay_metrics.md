## Delay Metrics

### Task 
1. Define promised date (estimated delivery date) and actual date (delivered to customer date).
2. Define late flag, seller dispatch time (purchase to handed to carrier), and carrier transit time (handed to carrier to delivered).
3. Decide how to treat canceled, unavailable, and not-yet-delivered orders.

### Strategies 
1. Estimated delivery date is a platform set date for package arrival to customer. But deliveries actually handled by separated delivery service. Actual date can be overdue from estimated date and will be flag as 'Overdue Delivered' on order status. 
2. Late flag or 'Overdue Delivered' will be set on order status to prevent unefficiency.
3. Canceled, unavailable, and not-yet-delivered orders will not be change. But not-yet-delivered will be handled using workflow function that automatically set overdue Delivered if its passing estimated package arrival date. 

### Strategies and Findings for Late Sellers Statistics
1. Create seller_scorecard
Built a mart model with one row per seller. It holds order count, late rate, average dispatch time (days) and average review score. Only delivered orders are counted. An order with multiple sellers counts for each seller on it. Review scores are averaged per order first, so orders with more than one review aren't over-weighted.

2. Require a minimum order count
Sellers need at least 30 delivered orders to be included (set by the min_seller_orders variable), so small samples do not distort the ranking. 627 sellers meet the threshold.

3. Rank by late orders and calculate cumulative share
Sellers are ranked by number of late orders, highest first. Each seller shows its share of all late orders and the running cumulative share. The total is 6,547 late orders across all sellers, including those below the 30-order minimum, so shares are not inflated.

4. Record how many sellers account for the first 50% of late orders
98 sellers (15.6% of the 627 qualifying sellers) account for the first 50% of late orders (50.05% at rank 98).

### Conclusion of Findings from Late Sellers Statistics 
Late deliveries are concentrated in a small group of sellers. 98 of 627 qualifying sellers (15.6%) cause half of all late orders, and the top 10 alone cause 15.7%. The largest single seller accounts for 2.63% of late orders (172 late out of 1,772).
- The top sellers rank high mainly because of volume (about 900 to 1,800 orders each). Their late rates are moderate, between 5.3% and 10.5%.
- The seller at rank 6 needs follow-up. Its average dispatch time is 11.3 days, against 1 to 3 days for the other top 10 sellers, and it has the lowest review score of the group (3.50).
- Ranking by late orders favors high-volume sellers. To find the worst sellers regardless of size, sort by late_rate. For example, the seller at rank 11 has a 19.0% late rate.


### Findings on Region Delay.

1. Average the geolocation table to one coordinate per zip prefix
Built int_geolocation_zip, which averages latitude and longitude per zip prefix. The raw table has many rows per prefix, and the result is 19.0k rows, one per zip prefix. Tests confirm zip_code_prefix is unique and not null, so joining it to orders does not duplicate rows.

2. Join customer and seller locations to each order
Built int_order_locations with one row per delivered order and seller. Each row has the customer state and zip, the seller state and zip, their coordinates and the seller-to-customer state pair. The geolocation joins are left joins, so orders are kept even when a zip prefix has no coordinates.

3. Build a region model with late rate by customer state and by state pair
Built region_delay with order count, late orders and late rate at two levels: 27 customer states and 412 seller-to-customer state pairs.

4. Note regions with too few orders to trust
Regions with fewer than 30 orders are flagged low_sample (set by the min_region_orders variable). No customer state is flagged, but 287 of 412 state pairs (70%) are, leaving 125 usable pairs.

### Conclusion from Region Delay Findings.

- Late deliveries are worst in the Northeast, and the best-performing states are in the South and Southeast.
- Worst states by late rate: AL (21.3%), MA (17.3%), SE (15.1%), PI (13.8%), CE (13.6%), then BA and RJ (12.0% each). All of these except RJ are in the Northeast.
- Best states: PR (4.0%), SP (4.4%) and MG (4.5%), the three largest sellers' home region.
- Biggest volume of late orders: SP (1,823), RJ (1,500) and MG (521). RJ is the one to watch. At 12.0% on 12,515 orders it has a high rate and a high volume, and the SP to RJ route alone accounts for 1,157 of its 1,500 late orders (14.0% of 8,274).
- Worst routes: SP to AL (23.7% on 257 orders), SP to MA (18.9% on 497) and SP to PI (16.3% on 331). Most of the worst pairs ship from SP to a Northeast state, so the problem looks like long-distance delivery from São Paulo more than any one state.


### Findings on Review Score Gap

1. Join reviews to orders, keeping one review per order
Built int_order_reviews with one review per order

2. Compare average review score for on-time and late orders
Built review_delay_gap from delivered orders with a known late status and a review. On-time orders average 4.29 (89,443 orders) and late orders 2.27 (6,381 orders), a gap of 2.02 points.

3. Break the gap down by days late

| Days late | Orders | Avg score | Gap vs on-time | Low score share (1-2) |
|---|---:|---:|---:|---:|
| On time | 89,443 | 4.29 | 0.00 | 9.3% |
| 1 day | 820 | 3.73 | -0.56 | 19.6% |
| 2-3 days | 1,032 | 2.94 | -1.35 | 42.1% |
| 4-7 days | 1,748 | 2.10 | -2.19 | 67.7% |
| 8-14 days | 1,446 | 1.67 | -2.62 | 80.2% |
| 15+ days | 1,335 | 1.72 | -2.57 | 78.4% |

### Conclusion from Review Score Gap Findings

- Late delivery is associated with much lower scores: 62.4% of late orders get 1 or 2 stars, against 9.3% of on-time orders.
- The damage starts early. Just 1 day late lowers the average by 0.56 points and roughly doubles the low score share.
- The steepest drop is within the first week: the average falls from 3.73 at 1 day late to 2.10 at 4-7 days late.
- Beyond 8 days the score levels off at about 1.7. The small rise at 15+ days is not meaningful enough to read as an improvement.
- Most late orders are badly late: 4,529 of 6,381 (71%) arrived 4 or more days after the estimate.
