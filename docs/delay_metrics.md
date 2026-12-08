## Delay Metrics

### Task 
1. Define promised date (estimated delivery date) and actual date (delivered to customer date).
2. Define late flag, seller dispatch time (purchase to handed to carrier), and carrier transit time (handed to carrier to delivered).
3. Decide how to treat canceled, unavailable, and not-yet-delivered orders.

### Strategies 
1. Estimated delivery date is a platform set date for package arrival to customer. But deliveries actually handled by separated delivery service. Actual date can be overdue from estimated date and will be flag as 'Overdue Delivered' on order status. 
2. Late flag or 'Overdue Delivered' will be set on order status to prevent unefficiency.
3. Canceled, unavailable, and not-yet-delivered orders will not be change. But not-yet-delivered will be handled using workflow function that automatically set overdue Delivered if its passing estimated package arrival date. 
