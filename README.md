# Standing Desk Sitting Duration Paradox Monitor

A blockchain-based smart contract system that tracks the ironic reality of expensive adjustable standing desks that remain permanently in the sitting position.

## Overview

This project monitors and records the actual usage patterns of standing desks, calculating the financial ROI deflation based on actual standing time versus the initial investment. It also tracks the recurring pattern of promising to "start using it tomorrow."

## Features

### Ergonomic Investment ROI Deflator
- Tracks total investment in ergonomic equipment
- Records actual time spent in standing position
- Calculates wasted money per minute of actual standing use
- Provides ROI metrics based on usage patterns

### Posture Improvement Intention Tracker
- Records daily commitments to improve desk usage
- Tracks intention vs. action gap
- Monitors streak of postponed standing sessions
- Logs reasons for delayed implementation

## Smart Contracts

### ergonomic-investment-roi-deflator.clar
Manages financial tracking and ROI calculations for standing desk investments. Calculates the cost per minute of actual standing time and tracks overall equipment utilization.

### posture-improvement-intention-tracker.clar
Records user intentions and promises related to desk usage. Tracks patterns of postponement and maintains a history of commitment vs. follow-through.

## Use Cases

- **Personal Accountability**: Track your own desk usage patterns
- **Workplace Analytics**: Monitor office equipment utilization
- **Health Research**: Study the gap between ergonomic intentions and actual behavior
- **Financial Planning**: Calculate true ROI on workplace wellness investments

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks blockchain environment

### Installation

```bash
clarinet install
```

### Testing

```bash
clarinet test
```

### Checking Contracts

```bash
clarinet check
```

## Contract Architecture

Both contracts operate independently without cross-contract calls or trait dependencies, ensuring simplicity and maintainability.

## Contributing

Contributions welcome for tracking additional ergonomic equipment usage patterns or enhancing ROI calculation algorithms.

## License

MIT License

## Acknowledgments

Dedicated to everyone with a standing desk that's been in the down position since the day it was installed.
