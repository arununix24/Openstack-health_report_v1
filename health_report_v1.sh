#!/bin/bash

# Timestamp
timestamp=$(date +"%Y-%m-%d %H:%M:%S")
echo "Juju Unit Status Report 📅 $timestamp"

# Instance Count
instance_count=$(openstack server list --all-projects -f value -c ID | wc -l)
echo "📦 Instance Count: $instance_count"

# Compute Services Down
echo "🖥️ Compute Services Down:"
down_hypervisors=$(openstack hypervisor list --long -f value -c "Hypervisor Hostname" -c "State" -c "Availability Zone" | grep -i down)
while IFS= read -r line; do
    host=$(echo "$line" | awk '{print $1}')
    az=$(echo "$line" | awk '{print $NF}')
    echo "⚠️ nova-compute is DOWN on host $host ($az)"
done <<< "$down_hypervisors"

# Function to check service status
check_service_status() {
    service=$1
    echo "🔹 *$service* status:"
    juju status "$service" --format=json | jq -r ".applications.\"$service\".units | keys[] as \$k | \"    ✅ \(\$k)\"" 2>/dev/null
}

# List of services to check
services=(
    ceph-mon
    cinder
    keystone
    glance
    neutron-api
    placement
    designate
    aodh
    octavia
    openstack-dashboard
    vault
    mysql-innodb-cluster
    rabbitmq-server
)

# Check each service
for svc in "${services[@]}"; do
    check_service_status "$svc"
done

# # # Webhook URL (replace with your actual Teams webhook URL)
# # webhook_url="https://opentextcorporation.webhook.office.com/webhookb2/bd3e5d6d-23be-4ea4-b2f5-aae8b7c9b3d8@10a18477-d533-4ecd-a78d-916dbd849d7c/IncomingWebhook/e7dc51f4e5124cd688207e11ecb18c91/7533d107-f31d-43b1-9c02-3079c25d16d2/V2hkH6X8D4uWcKvuJTU09R3sD-TQAVnLEm-SdQX7eBziQ1"

# # # Capture the report output into a variable
# # report=$(bash "$0" | sed 's/"/\\"/g')

# # # Send the report to Teams
# # curl -H "Content-Type: application/json" -d "{
# #   \"text\": \"$report\"
# # }" "$webhook_url"

 generate_report() {
     # Your existing report logic goes here
     echo "Juju Unit Status Report 📅 $(date +"%Y-%m-%d %H:%M:%S")"
     # ... rest of your report generation ...
 }

# Capture report
report=$(generate_report | sed 's/"/\\"/g')

# Send to workflow
workflow_url="https://default10a18477d5334ecda78d916dbd849d.7c.environment.api.powerplatform.com:443/powerautomate/automations/direct/workflows/813acbf4afdf47e1a743585372a8e624/triggers/manual/paths/invoke?api-version=1&sp=%2Ftriggers%2Fmanual%2Frun&sv=1.0&sig=8fAKwryguiKgTUOy_Yjd-qeQeBivf10HgxVFgH15-Zs"
curl -X POST "$workflow_url" \
     -H "Content-Type: application/json" \
     -d "{\"text\": \"$report\"}"


