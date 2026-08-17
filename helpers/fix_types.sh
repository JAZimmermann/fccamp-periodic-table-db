#!/bin/bash
# Attempt to update the `types` for `properties` table` by making use of the `types` table

PSQL="psql --username=freecodecamp --dbname=periodic_table -t -c"
PSQL_WITH_HEADERS="psql --username=freecodecamp --dbname=periodic_table -c"
PSQL_NO_ALIGN="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

# TODO: Should there be a check to make sure that `properties.type_id` has more than 1 distinct value to make sure this has not been successfully run before?

# PROPERTY_DISTINCT_TYPES="$($PSQL_NO_ALIGN "SELECT DISTINCT(type) FROM properties;")"
TYPES_LIST="$($PSQL "SELECT * FROM types ORDER BY type_id;")"
echo "${TYPES_LIST[@]}"

echo "${TYPES_LIST[@]}" | while read TYPE_ID BAR PTYPE; do
  echo -e "\nUpdating type_id for type = $PTYPE within properties to $TYPE_ID..."
  UPDATE_TYPE_ID_RESULT="$($PSQL "UPDATE properties SET type_id = $TYPE_ID WHERE type = '$PTYPE';")"
  if [[ $UPDATE_TYPE_ID_RESULT == "UPDATE"* ]]; then
    echo "Properties type = $PTYPE updated with type_id $TYPE_ID."
  else
    echo "Properties failed to update type_id $TYPE_ID for type = $PTYPE!"
  fi
done


