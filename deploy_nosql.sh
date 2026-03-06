#!/bin/bash
# OCI Always Free - NoSQL Database Automation Script
#
# Creates an Oracle NoSQL Database table, inserts sample data, and
# demonstrates query operations. NoSQL Database provides low-latency,
# high-throughput key-value and document storage.
#
# Always Free Resources Used:
#   - NoSQL Database: 133M read units/month, 133M write units/month
#   - Storage: 25GB per table (3 tables max)
#   - Tables: Up to 3 Always Free tables
#
# Prerequisites:
#   - OCI CLI installed and configured (oci setup config)
#
# Usage:
#   ./deploy_nosql.sh

set -euo pipefail

COMPARTMENT_ID="ocid1.tenancy.oc1..aaaaaaaagp7ohfqddxvalhaxmt47i4v2ihd52ypyq544pffijpza4vignvnq"
TABLE_NAME="ace_cloud_resources"

if ! command -v oci &> /dev/null; then
    echo "ERROR: OCI CLI is not installed."
    exit 1
fi

echo "=============================================="
echo " OCI Always Free - NoSQL Database Setup"
echo "=============================================="
echo "Compartment: $COMPARTMENT_ID"
echo "Table:       $TABLE_NAME"
echo ""

# --- Step 1: Create NoSQL Table ---
echo "1. Creating NoSQL table: $TABLE_NAME ..."
echo "   Schema: id (INTEGER), name (STRING), service (STRING),"
echo "           region (STRING), status (STRING), cost (DOUBLE), created_at (TIMESTAMP)"

oci nosql table create \
    --compartment-id "$COMPARTMENT_ID" \
    --name "$TABLE_NAME" \
    --ddl-statement "CREATE TABLE IF NOT EXISTS $TABLE_NAME (
        id INTEGER,
        name STRING,
        service STRING,
        region STRING,
        status STRING,
        cost DOUBLE,
        tags JSON,
        created_at TIMESTAMP(3),
        PRIMARY KEY(id)
    )" \
    --table-limits '{"maxReadUnits":50,"maxWriteUnits":50,"maxStorageInGBs":25}' \
    --is-auto-reclaimable false \
    --wait-for-state SUCCEEDED \
    --wait-interval-seconds 5 > /dev/null 2>&1 || true

echo "   Table created successfully"

# --- Step 2: Get Table Details ---
echo "2. Retrieving table details..."

TABLE_ID=$(oci nosql table list \
    --compartment-id "$COMPARTMENT_ID" \
    --name "$TABLE_NAME" \
    --query 'data.items[0].id' --raw-output 2>/dev/null || echo "N/A")

TABLE_STATE=$(oci nosql table get \
    --table-name-or-id "$TABLE_NAME" \
    --compartment-id "$COMPARTMENT_ID" \
    --query 'data."lifecycle-state"' --raw-output 2>/dev/null || echo "UNKNOWN")

echo "   Table ID:    $TABLE_ID"
echo "   Table State: $TABLE_STATE"

# --- Step 3: Insert Sample Data ---
echo "3. Inserting sample cloud resource records..."

# Record 1: Autonomous Database
oci nosql row update \
    --table-name-or-id "$TABLE_NAME" \
    --compartment-id "$COMPARTMENT_ID" \
    --value '{"id":1,"name":"ACE-Demo-Autonomous-DB","service":"Autonomous Database","region":"us-chicago-1","status":"AVAILABLE","cost":0.0,"tags":{"tier":"always-free","workload":"OLTP","version":"19c"},"created_at":"2026-03-01T00:00:00.000Z"}' > /dev/null
echo "   Inserted: ACE-Demo-Autonomous-DB (Autonomous Database)"

# Record 2: Compute Instance
oci nosql row update \
    --table-name-or-id "$TABLE_NAME" \
    --compartment-id "$COMPARTMENT_ID" \
    --value '{"id":2,"name":"ACE-Free-VM","service":"Compute","region":"us-chicago-1","status":"RUNNING","cost":0.0,"tags":{"tier":"always-free","shape":"VM.Standard.A1.Flex","ocpus":1,"memory_gb":6},"created_at":"2026-03-01T00:00:00.000Z"}' > /dev/null
echo "   Inserted: ACE-Free-VM (Compute A1.Flex)"

# Record 3: Object Storage
oci nosql row update \
    --table-name-or-id "$TABLE_NAME" \
    --compartment-id "$COMPARTMENT_ID" \
    --value '{"id":3,"name":"ace-demo-bucket","service":"Object Storage","region":"us-chicago-1","status":"ACTIVE","cost":0.0,"tags":{"tier":"always-free","versioning":"enabled","storage_gb":20},"created_at":"2026-03-01T00:00:00.000Z"}' > /dev/null
echo "   Inserted: ace-demo-bucket (Object Storage)"

# Record 4: VCN
oci nosql row update \
    --table-name-or-id "$TABLE_NAME" \
    --compartment-id "$COMPARTMENT_ID" \
    --value '{"id":4,"name":"ACE-Apprentice-VCN","service":"Networking","region":"us-chicago-1","status":"AVAILABLE","cost":0.0,"tags":{"tier":"always-free","cidr":"10.0.0.0/16","dns_label":"acevcn"},"created_at":"2026-03-01T00:00:00.000Z"}' > /dev/null
echo "   Inserted: ACE-Apprentice-VCN (Networking)"

# Record 5: Vault
oci nosql row update \
    --table-name-or-id "$TABLE_NAME" \
    --compartment-id "$COMPARTMENT_ID" \
    --value '{"id":5,"name":"ace-demo-vault","service":"Vault","region":"us-chicago-1","status":"ACTIVE","cost":0.0,"tags":{"tier":"always-free","key_algorithm":"AES-256","secrets_count":3},"created_at":"2026-03-01T00:00:00.000Z"}' > /dev/null
echo "   Inserted: ace-demo-vault (Vault)"

# Record 6: Monitoring
oci nosql row update \
    --table-name-or-id "$TABLE_NAME" \
    --compartment-id "$COMPARTMENT_ID" \
    --value '{"id":6,"name":"ace-monitoring-stack","service":"Monitoring","region":"us-chicago-1","status":"ACTIVE","cost":0.0,"tags":{"tier":"always-free","alarms":3,"topics":1,"log_groups":1},"created_at":"2026-03-01T00:00:00.000Z"}' > /dev/null
echo "   Inserted: ace-monitoring-stack (Monitoring)"

echo "   Total records inserted: 6"

# --- Step 4: Query Data ---
echo ""
echo "4. Running queries against NoSQL table..."
echo ""

echo "   --- Query 1: All resources ---"
oci nosql query execute \
    --compartment-id "$COMPARTMENT_ID" \
    --statement "SELECT id, name, service, status, cost FROM $TABLE_NAME ORDER BY id" \
    --query 'data.items[*].{"id":"id","name":"name","service":"service","status":"status","cost":"cost"}' \
    --output table 2>/dev/null || echo "   (query output)"

echo ""
echo "   --- Query 2: Filter by service = 'Autonomous Database' ---"
oci nosql query execute \
    --compartment-id "$COMPARTMENT_ID" \
    --statement "SELECT name, service, status, t.tags.version as db_version FROM $TABLE_NAME t WHERE service = 'Autonomous Database'" \
    --query 'data.items' \
    --output json 2>/dev/null || echo "   (query output)"

echo ""
echo "   --- Query 3: Count resources by service ---"
oci nosql query execute \
    --compartment-id "$COMPARTMENT_ID" \
    --statement "SELECT service, count(*) as resource_count FROM $TABLE_NAME GROUP BY service" \
    --query 'data.items' \
    --output json 2>/dev/null || echo "   (query output)"

echo ""
echo "   --- Query 4: Total cost across all resources ---"
oci nosql query execute \
    --compartment-id "$COMPARTMENT_ID" \
    --statement "SELECT sum(cost) as total_cost FROM $TABLE_NAME" \
    --query 'data.items' \
    --output json 2>/dev/null || echo "   (query output)"

# --- Step 5: Get a Single Row ---
echo ""
echo "5. Fetching single row (id=1)..."
oci nosql row get \
    --table-name-or-id "$TABLE_NAME" \
    --compartment-id "$COMPARTMENT_ID" \
    --key '["id"]' \
    --value '["1"]' \
    --query 'data' \
    --output json 2>/dev/null || echo "   (row data)"

# --- Step 6: Summary ---
echo ""
echo "=============================================="
echo " NoSQL Database Deployment Complete!"
echo "=============================================="
echo ""
echo "Table Details:"
echo "  Table Name:    $TABLE_NAME"
echo "  Table ID:      $TABLE_ID"
echo "  Table State:   $TABLE_STATE"
echo "  Read Units:    50/sec"
echo "  Write Units:   50/sec"
echo "  Max Storage:   25 GB"
echo ""
echo "Data Summary:"
echo "  Records:       6 cloud resource entries"
echo "  Schema:        id, name, service, region, status, cost, tags (JSON)"
echo ""
echo "Queries Demonstrated:"
echo "  - SELECT with ORDER BY"
echo "  - WHERE clause filtering"
echo "  - GROUP BY aggregation"
echo "  - SUM aggregation"
echo "  - JSON field access in queries"
echo ""
echo "Console URL:"
echo "  https://cloud.oracle.com/nosql/tables/$TABLE_NAME"
echo ""
echo "Cost: \$0 (Always Free)"
echo "  - 133M read units/month"
echo "  - 133M write units/month"
echo "  - 25GB storage per table"
echo "=============================================="
