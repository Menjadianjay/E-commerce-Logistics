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