# Pharmaceutical Traceability

Anti-counterfeiting system tracking pharmaceutical products from manufacturing to patient delivery with blockchain verification.

## Overview

Pharmaceutical Traceability creates an immutable supply chain tracking system for medications, ensuring authenticity at every stage from production to patient. The platform combats counterfeit drugs while ensuring regulatory compliance.

## Key Features

### Product Authentication
- Unique product identifiers
- Tamper-proof verification
- Batch tracking
- Expiry monitoring

### Supply Chain Tracking
- Manufacturing origin
- Distribution checkpoints
- Pharmacy verification
- Patient delivery

### Anomaly Detection
- Counterfeit alerts
- Route deviation detection
- Temperature breach monitoring
- Unauthorized access alerts

### Regulatory Compliance
- FDA requirements
- DSCSA compliance
- EU FMD standards
- Audit trail generation

## Smart Contracts

### pharma-track-validator
Core contract managing pharmaceutical tracking:
- Register medications with unique identifiers
- Verify authenticity at each supply chain stage
- Alert on anomalies and suspicious activities
- Ensure regulatory compliance
- Track temperature-sensitive shipments
- Generate compliance reports

## Use Cases

1. **Prescription Drugs**: Track controlled substances
2. **Vaccines**: Monitor cold chain compliance
3. **Clinical Trials**: Track investigational drugs
4. **Hospital Supply**: Verify bulk orders
5. **Patient Safety**: Authenticate before administration

## Getting Started

### Installation

```bash
git clone <repository-url>
cd Pharmaceutical-Traceability
npm install
clarinet check
```

### Deployment

```bash
clarinet deploy --testnet
```

## Contract Functions

### Public Functions
- `register-medication`: Register new pharmaceutical product
- `record-movement`: Log supply chain movement
- `verify-authenticity`: Verify product authenticity
- `report-anomaly`: Report suspicious activity
- `update-status`: Update product status
- `mark-dispensed`: Mark as dispensed to patient

### Read-Only Functions
- `get-medication-info`: Get product details
- `get-movement-history`: Get complete journey
- `check-authenticity`: Verify legitimacy
- `get-current-location`: Get current location
- `get-anomalies`: Get reported anomalies

## License

MIT License
