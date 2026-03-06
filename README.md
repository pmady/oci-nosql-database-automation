# OCI Always Free - NoSQL Database Automation

Automated deployment of an Oracle NoSQL Database table with sample data insertion and SQL-like query operations. Demonstrates high-throughput key-value and document storage on OCI. **100% Always Free tier — zero cost.**

## What This Creates

| Resource | Details | Cost |
|----------|---------|------|
| **NoSQL Table** | `ace_cloud_resources` with JSON support | Free (25GB) |
| **Sample Data** | 6 cloud resource inventory records | Free |
| **Queries** | SELECT, WHERE, GROUP BY, SUM, JSON field access | Free |

## Prerequisites

- **OCI CLI** installed and configured (`oci setup config`)
- Or use **OCI Cloud Shell** (pre-configured, no setup needed)

## Usage

```bash
git clone https://github.com/pmady/oci-nosql-database-automation.git
cd oci-nosql-database-automation
chmod +x deploy_nosql.sh
./deploy_nosql.sh
```

## What the Script Does

1. **Creates** a NoSQL table with a flexible schema (integer, string, double, JSON, timestamp)
2. **Inserts** 6 sample records representing OCI cloud resources
3. **Runs** 4 different SQL queries demonstrating NoSQL query capabilities
4. **Fetches** a single row by primary key
5. **Outputs** table details, data summary, and query results

## Table Schema

```sql
CREATE TABLE ace_cloud_resources (
    id          INTEGER,
    name        STRING,
    service     STRING,
    region      STRING,
    status      STRING,
    cost        DOUBLE,
    tags        JSON,
    created_at  TIMESTAMP(3),
    PRIMARY KEY(id)
)
```

## Sample Data

| id | name | service | status | cost |
|----|------|---------|--------|------|
| 1 | ACE-Demo-Autonomous-DB | Autonomous Database | AVAILABLE | $0 |
| 2 | ACE-Free-VM | Compute | RUNNING | $0 |
| 3 | ace-demo-bucket | Object Storage | ACTIVE | $0 |
| 4 | ACE-Apprentice-VCN | Networking | AVAILABLE | $0 |
| 5 | ace-demo-vault | Vault | ACTIVE | $0 |
| 6 | ace-monitoring-stack | Monitoring | ACTIVE | $0 |

## Queries Demonstrated

```sql
-- All resources ordered by ID
SELECT id, name, service, status, cost FROM ace_cloud_resources ORDER BY id

-- Filter by service type
SELECT name, service, status FROM ace_cloud_resources WHERE service = 'Autonomous Database'

-- Count resources by service
SELECT service, count(*) as resource_count FROM ace_cloud_resources GROUP BY service

-- Total cost (proves everything is free!)
SELECT sum(cost) as total_cost FROM ace_cloud_resources
```

## OCI Services Demonstrated

- **Oracle NoSQL Database** — Fully managed, low-latency key-value and document database
- **NoSQL DDL** — Table creation with flexible schema including JSON columns
- **NoSQL DML** — Row insert/update operations with JSON data
- **NoSQL SQL** — Rich SQL-like queries with aggregation, filtering, and JSON access
- **OCI CLI** — Command-line database automation

## Always Free Tier Limits

| Resource | Limit |
|----------|-------|
| Tables | 3 Always Free tables |
| Read Units | 133M/month |
| Write Units | 133M/month |
| Storage per Table | 25 GB |

## Use Cases for NoSQL Database

- **IoT Data Ingestion** — High-throughput sensor data storage
- **User Session Storage** — Low-latency session management
- **Cloud Resource Inventory** — Track and query cloud infrastructure (this demo)
- **Event Logging** — Flexible schema for varied event types
- **Content Metadata** — Document storage with JSON flexibility

## Cleanup

```bash
# Delete the table
oci nosql table delete \
    --table-name-or-id ace_cloud_resources \
    --compartment-id <COMPARTMENT_OCID> \
    --is-if-exists true
```

## Related

- [oci-autonomous-db-apex](https://github.com/pmady/oci-autonomous-db-apex) — Autonomous Database + Oracle APEX
- [oci-vm-quickstart-k8s](https://github.com/pmady/oci-vm-quickstart-k8s) — Networking + Compute VM
- [oci-object-storage-automation](https://github.com/pmady/oci-object-storage-automation) — Object Storage automation
- [oci-vault-secrets-automation](https://github.com/pmady/oci-vault-secrets-automation) — Vault & Secrets management
- [oci-monitoring-notifications](https://github.com/pmady/oci-monitoring-notifications) — Monitoring & Notifications
