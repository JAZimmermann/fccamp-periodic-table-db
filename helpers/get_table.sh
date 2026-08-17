#!/bin/bash
# Get the full, current Periodic Table

PSQL="psql --username=freecodecamp --dbname=periodic_table -t -c"
PSQL_WITH_HEADERS="psql --username=freecodecamp --dbname=periodic_table -c"
PSQL_NO_ALIGN="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

function capture_table() {
  FILE_PATH=""
  # TODO: check if it's a valid path?
  if [[ $1 ]]; then
    FILE_PATH=$1
    # echo -e "\nFile Path Input: $FILE_PATH"
  fi

  FULL_TABLE="$($PSQL_WITH_HEADERS "SELECT atomic_number, symbol, name, types.type, atomic_mass, melting_point_celsius, boiling_point_celsius FROM elements FULL JOIN properties USING(atomic_number) LEFT JOIN types USING(type_id) ORDER BY atomic_number;")"
  if [[ -z $FULL_TABLE ]]; then
    echo -e "\nTable empty. Check database."
    exit
  fi

  if [[ -z $FILE_PATH ]]; then
    echo -e "\n$FULL_TABLE\n"
  else
    echo -e "Current Periodic Table\n" > $FILE_PATH
    # TODO: perhaps drop the footer with the row count
    echo -e "$FULL_TABLE\n" >> $FILE_PATH
    echo -e "\nFull table written to $FILE_PATH."
  fi

}

capture_table $@
