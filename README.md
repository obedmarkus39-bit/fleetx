
## Overview

FleetX is a blockchain-based fleet tracking system that provides immutable records of vehicle movements, maintenance, fuel consumption, and driver assignments. Built on the Stacks blockchain using Clarity smart contracts, FleetX ensures transparency, accountability, and tamper-proof logging for fleet management operations.

## Features

### Vehicle Management
- Register and manage fleet vehicles with detailed specifications
- Track vehicle status (active, inactive, maintenance, retired)
- Store vehicle metadata including make, model, year, VIN, and license plate
- Maintain complete vehicle lifecycle history

### Movement Tracking
- Record timestamped vehicle movements with GPS coordinates
- Track mileage and distance traveled
- Log driver assignments for each trip
- Capture route information and trip purposes

### Maintenance Records
- Log all maintenance activities with detailed descriptions
- Track maintenance costs and service providers
- Schedule and record preventive maintenance
- Maintain complete maintenance history per vehicle

### Fuel Management
- Record fuel transactions with quantity and cost
- Track fuel efficiency metrics
- Monitor fuel consumption patterns
- Maintain fuel purchase history

### Driver Management
- Register drivers with license information
- Track driver-vehicle assignments
- Monitor driver activity and trip history
- Manage driver status and permissions

### Administrative Controls
- Owner-based access control
- Pause/unpause system operations
- Administrative override capabilities
- Fleet-wide reporting and analytics

## Smart Contract Architecture

The FleetX smart contract is built with the following core components:

### Data Structures
- **Vehicles Map**: Stores complete vehicle information
- **Movements Map**: Records all vehicle movements
- **Maintenance Records**: Tracks maintenance activities
- **Fuel Records**: Logs fuel transactions
- **Drivers Map**: Manages driver information
- **Statistics**: Aggregates fleet-wide metrics

### Key Functions

#### Public Functions
- `register-vehicle`: Add new vehicles to the fleet
- `update-vehicle-status`: Change vehicle operational status
- `record-movement`: Log vehicle trips and movements
- `record-maintenance`: Document maintenance activities
- `record-fuel`: Track fuel purchases
- `register-driver`: Add drivers to the system
- `assign-driver`: Link drivers to vehicles
- `get-vehicle-stats`: Retrieve vehicle-specific metrics

#### Read-Only Functions
- `get-vehicle`: Retrieve vehicle details
- `get-movement`: Access movement records
- `get-maintenance-record`: View maintenance history
- `get-fuel-record`: Access fuel transaction data
- `get-driver`: Retrieve driver information
- `get-fleet-stats`: View aggregated fleet statistics

## Usage

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for deployment
- Basic understanding of Clarity smart contracts

### Development

1. **Check Contract Syntax**
   ```bash
   clarinet check
   ```

2. **Run Tests**
   ```bash
   npm test
   ```

3. **Deploy to Devnet**
   ```bash
   clarinet integrate
   ```

### Example Operations

#### Register a Vehicle
```clarity
(contract-call? .fleetx register-vehicle 
  "Toyota" 
  "Camry" 
  u2022 
  "1HGBH41JXMN109186" 
  "ABC-1234")
```

#### Record Movement
```clarity
(contract-call? .fleetx record-movement 
  u1 
  40.7128 
  -74.0060 
  40.7589 
  -73.9851 
  u25 
  u1625097600 
  "Client delivery")
```

#### Log Maintenance
```clarity
(contract-call? .fleetx record-maintenance 
  u1 
  "Oil Change" 
  u75 
  "Quick Lube" 
  u1625097600)
```

## Security Features

- Owner-only administrative functions
- Contract pause mechanism for emergency stops
- Input validation on all public functions
- Immutable record keeping
- No cross-contract dependencies

## Data Integrity

All records are stored on-chain and cannot be modified or deleted once written, ensuring:
- Complete audit trail
- Tamper-proof logs
- Transparent operations
- Historical data preservation

## License

MIT License - See LICENSE file for details

## Support

For issues, questions, or contributions, please visit the project repository.

## Roadmap

- [ ] Integration with GPS devices
- [ ] Mobile app for drivers
- [ ] Advanced analytics dashboard
- [ ] Multi-organization support
- [ ] Automated reporting features
