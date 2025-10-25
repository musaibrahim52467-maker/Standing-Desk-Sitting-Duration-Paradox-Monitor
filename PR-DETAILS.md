## Overview

This PR introduces two smart contracts designed to track and monitor standing desk usage patterns, calculating the real-world return on investment for ergonomic furniture purchases.

## Contracts Added

### ergonomic-investment-roi-deflator.clar (239 lines)

A comprehensive contract that manages financial tracking for standing desk investments.

**Key Features:**
- Register standing desk purchases with price, date, and name
- Log individual usage sessions (standing vs sitting)
- Calculate cost per standing minute
- Track ROI based on actual standing time
- Monitor waste percentage across total usage
- Global statistics across all tracked desks

**Public Functions:**
- `register-desk` - Register a new standing desk investment
- `log-usage-session` - Record standing or sitting session duration
- `update-desk-price` - Adjust purchase price if needed

**Read-Only Functions:**
- `get-desk-info` - Retrieve complete desk details
- `get-desk-roi` - Calculate ROI percentage
- `get-cost-per-standing-minute` - Actual cost efficiency
- `get-waste-percentage` - Time spent sitting vs standing
- `get-global-stats` - Network-wide statistics

### posture-improvement-intention-tracker.clar (334 lines)

Tracks the gap between ergonomic intentions and actual follow-through behavior.

**Key Features:**
- User registration system
- Log intentions with target dates and priorities
- Track daily commitments
- Record postponement reasons
- Monitor success streaks
- Calculate intention fulfillment rates

**Public Functions:**
- `register-user` - Create user profile
- `log-intention` - Record a new posture improvement goal
- `fulfill-intention` - Mark intention as completed
- `log-daily-commitment` - Set daily ergonomic goals
- `postpone-commitment` - Document delayed actions
- `complete-commitment` - Mark daily goal as achieved

**Read-Only Functions:**
- `get-user-stats` - View user performance metrics
- `get-success-rate` - Calculate completion percentage
- `get-intention-gap` - Measure unfulfilled intentions
- `get-global-stats` - Network-wide behavioral patterns

## Technical Implementation

**Data Structures:**
- Multiple data maps for efficient storage and retrieval
- Counter systems for generating unique IDs
- Global state variables for network statistics
- Proper error handling with descriptive codes

**Best Practices:**
- No cross-contract dependencies
- No trait implementations (standalone contracts)
- Clean separation of concerns
- Comprehensive read-only functions for data queries
- Private helper functions for calculations

## Testing

Both contracts pass `clarinet check` successfully with only standard warnings about unchecked data (which is expected for user input).

## Use Cases

1. **Personal Accountability** - Track your own desk usage and commitment patterns
2. **Corporate Wellness** - Monitor ROI on ergonomic equipment investments
3. **Behavioral Research** - Study intention-action gaps in health behaviors
4. **Financial Analysis** - Calculate true cost-per-use for office equipment

## Statistics Tracked

**Financial Metrics:**
- Total investment amount
- Standing minutes logged
- Cost per standing minute
- Waste percentage
- Global investment totals

**Behavioral Metrics:**
- Total intentions set
- Intentions fulfilled
- Current streaks
- Longest streaks
- Postponement frequency
- Success rates

## Future Enhancements

- Add session analytics and reporting
- Implement achievement badges
- Create leaderboards for most efficient users
- Add team/organization grouping features
- Integrate with IoT desk height sensors
