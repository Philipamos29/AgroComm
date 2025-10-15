# AgroComm - Blockchain Community Farming Projects 🌱

## Overview

AgroComm is a comprehensive blockchain-based platform for managing community farming projects and shared agricultural resources. Built on Stacks using Clarity smart contracts, this system enables communities to coordinate farming activities, share resources, manage plots, track harvests, and distribute yields fairly among participants.

## 🎯 Core Features

### Community Farm Management
- **Farm Registration**: Create and register community farming projects
- **Plot Allocation**: Assign and manage individual farming plots within community farms  
- **Member Management**: Track community members and their contributions
- **Harvest Tracking**: Record and monitor harvest yields from each plot

### Resource Sharing System
- **Equipment Sharing**: Community-owned farming tools and equipment management
- **Resource Booking**: Schedule and reserve shared farming resources
- **Contribution Tracking**: Monitor member contributions (labor, materials, funds)
- **Fair Distribution**: Automated yield distribution based on contributions

## 🏗️ System Architecture

The AgroComm system consists of two main smart contracts:

1. **farm-registry.clar** - Core farm and plot management system
2. **resource-sharing.clar** - Resource sharing and contribution tracking system

## 📋 Contract Details

### Farm Registry Contract

**Key Data Structures:**
- Community farm profiles with detailed information
- Plot assignments and ownership tracking
- Member registration and participation records
- Harvest records with yield tracking

**Main Functions:**
- `register-farm`: Create a new community farming project
- `register-member`: Join a community farming project
- `allocate-plot`: Assign farming plots to community members
- `record-harvest`: Log harvest yields from individual plots
- `transfer-plot`: Transfer plot ownership between members
- `update-farm-info`: Update community farm details
- `get-farm-info`: Retrieve community farm information
- `get-plot-info`: Get detailed plot information

### Resource Sharing Contract

**Key Features:**
- Equipment and tool inventory management
- Resource booking and scheduling system
- Member contribution tracking (labor, materials, funds)
- Automated yield distribution calculations

**Main Functions:**
- `add-resource`: Register new shared equipment/tools
- `book-resource`: Reserve equipment for specific time periods
- `record-contribution`: Log member contributions to the community
- `calculate-distribution`: Determine fair yield distribution
- `claim-yield`: Allow members to claim their share of harvests
- `return-resource`: Mark equipment as returned and available

## 🚀 Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for transactions
- Node.js and npm (for testing)

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd AgroComm
```

2. Install dependencies:
```bash
npm install
```

3. Check contract syntax:
```bash
clarinet check
```

4. Run tests:
```bash
clarinet test
```

## 💼 Usage Examples

### Creating a Community Farm

```clarity
(contract-call? .farm-registry register-farm 
    "Green Valley Community Farm" ;; name
    "Organic vegetables and herbs" ;; description  
    "123 Farm Road, Valley Town" ;; location
    u50 ;; total-plots
    u1000000 ;; plot-fee (0.001 STX per plot)
)
```

### Registering as a Community Member

```clarity
(contract-call? .farm-registry register-member 
    u1 ;; farm-id
    "John Farmer" ;; member-name
    "john@email.com" ;; contact
)
```

### Booking Shared Equipment

```clarity
(contract-call? .resource-sharing book-resource 
    u1 ;; resource-id (tractor, tools, etc.)
    u1000 ;; start-block
    u2000 ;; end-block
)
```

### Recording a Harvest

```clarity
(contract-call? .farm-registry record-harvest 
    u1 ;; farm-id
    u5 ;; plot-id
    u50 ;; yield-amount (in kg or other units)
    "Tomatoes" ;; crop-type
)
```

## 🔐 Security Features

- **Member-based Access**: Plot operations restricted to registered members
- **Plot Ownership**: Secure plot allocation and transfer system
- **Resource Booking**: Prevents double-booking of shared equipment
- **Contribution Tracking**: Immutable record of all member contributions
- **Automated Distribution**: Fair and transparent yield sharing

## 📊 Farm Types & Resources

### Farm Categories
- `u1` - Vegetable Gardens
- `u2` - Fruit Orchards  
- `u3` - Herb Gardens
- `u4` - Grain Fields
- `u5` - Mixed Agriculture

### Shared Resource Types
- `u1` - Hand Tools (shovels, hoes, pruners)
- `u2` - Power Tools (tillers, chainsaws)
- `u3` - Heavy Equipment (tractors, cultivators)
- `u4` - Irrigation Systems
- `u5` - Processing Equipment
- `u6` - Transportation Vehicles

### Contribution Types
- `u1` - Labor Hours
- `u2` - Material Contributions (seeds, fertilizer, etc.)
- `u3` - Financial Contributions
- `u4` - Equipment Donations
- `u5` - Infrastructure Development

## 🌱 Community Benefits

- **Shared Costs**: Reduce individual farming expenses through resource sharing
- **Knowledge Exchange**: Community members learn from each other
- **Sustainable Practices**: Encourage environmentally friendly farming
- **Food Security**: Increase local food production and access
- **Fair Distribution**: Transparent and equitable yield sharing
- **Community Building**: Strengthen local relationships and cooperation

## 🎛️ Admin Functions

Farm administrators have access to additional functions:
- Farm configuration and plot management
- Resource inventory management  
- Member approval and management
- Harvest validation and distribution oversight
- Equipment maintenance scheduling

## 🧪 Testing

The project includes comprehensive tests covering:
- Farm registration and management workflows
- Plot allocation and transfer processes
- Resource booking and sharing systems
- Contribution tracking and yield distribution
- Edge cases and error handling scenarios

Run tests with:
```bash
clarinet test
```

## 📈 Yield Distribution Algorithm

The system uses a fair distribution algorithm based on:
1. **Plot Size**: Larger plots receive proportionally more yield
2. **Labor Contribution**: Members who contribute more labor hours get bonus shares
3. **Material Contributions**: Seed, fertilizer, and tool contributions are factored in
4. **Equipment Usage**: Efficient use of shared resources is rewarded
5. **Community Participation**: Active participation in farm governance

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🆘 Support

For support and questions:
- Create an issue on GitHub
- Contact the development team
- Join our community farming Discord
- Check the documentation wiki

## 🔮 Future Enhancements

- **Weather Integration**: Smart contracts triggered by weather data
- **Market Integration**: Direct-to-consumer sales platform
- **Crop Planning**: AI-assisted planting and harvest scheduling
- **Supply Chain Tracking**: Full traceability from seed to plate
- **Sustainability Metrics**: Carbon footprint and environmental impact tracking
- **Mobile App**: User-friendly mobile interface for farmers

## 🌍 Environmental Impact

AgroComm promotes:
- **Sustainable Farming**: Encouraging organic and regenerative practices
- **Resource Efficiency**: Optimal utilization of farming equipment and tools
- **Local Food Systems**: Reducing transportation and packaging waste
- **Community Resilience**: Building local food security and self-sufficiency
- **Knowledge Preservation**: Documenting traditional farming techniques

---

**Built with ❤️ for sustainable community agriculture using Clarity and Stacks blockchain technology**