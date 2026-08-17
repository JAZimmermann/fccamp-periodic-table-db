#!/bin/bash
# Script to query and return information about a requested element

readonly PSQL="psql --username=freecodecamp --dbname=periodic_table -t -c"
readonly PSQL_NO_ALIGN="$(echo $PSQL | sed -e "s/-c$/--no-align -c/")"

###########################################################################
# Display script usage description.
###########################################################################
function usage() {
  echo "Usage: ${0} <ATOMIC_NUMBER|SYMBOL|NAME>" >&2
  # TODO: Better desciption
  echo 'Locate and display information found for given an element search parameter.' >&2
  echo '  <ATOMIC_NUMBER>     Search by the Atomic Number of an element' >&2
  echo '  <SYMBOL>            Search by the Symbol of an element' >&2
  echo '  <NAME>              Search by the Name of an element' >&2
  exit 1
}


###########################################################################
# Attempt to collect and parse any given arguments.
# Arguments:
#   ARGS: Possible user provided arguments.
###########################################################################
function parse_arguments() {
  # Check if argument given
  # if not, display useage --typically, but the test is for the one single line of response...
  if [[ -z $@ ]]; then
    echo "Please provide an element as an argument."
    # usage
  else
    # Run main
    main "${@}"
  fi
}


#################################################################################
# Build a full Select Query string based on the given Element value.
# Arguments:
#   ELEMENT_TO_FIND: Element atomic number, symbol, or name value to search for. 
# Outputs:
#   Generated query string
#################################################################################
function get_query_statement() {
  ELEMENT_TO_FIND=$1
  # echo -e "\nSearch parameter: $ELEMENT_TO_FIND"

  # Determine query conditions based upon element value data type
  shopt -s nocasematch  # handle case-insensitive matching *BASH ONLY*
  case $ELEMENT_TO_FIND in
    [0-9]* ) KEY_CONDITIONS="atomic_number = $ELEMENT_TO_FIND"
    ;;
    [a-z]* )
      # Make sure search parameters are first character capitalized as within table
      KEY_CONDITIONS="name = INITCAP('$ELEMENT_TO_FIND') OR symbol = INITCAP('$ELEMENT_TO_FIND')"
    ;;
  esac
  shopt -s nocasematch

  # Check if argument (`atomic_number`, `symbol`, or `name`) finds element within database
  SELECT_STATEMENT="SELECT atomic_number, symbol, name, types.type, atomic_mass, melting_point_celsius, boiling_point_celsius"
  FROM_TABLES_STATEMENT="FROM elements FULL JOIN properties USING(atomic_number) LEFT JOIN types USING(type_id)"
  CONDITION_STATMENT="WHERE $KEY_CONDITIONS"
  ORDER_BY_STATEMENT="ORDER BY atomic_number"
  FULL_QUERY_STATEMENT="$SELECT_STATEMENT $FROM_TABLES_STATEMENT $CONDITION_STATMENT $ORDER_BY_STATEMENT"

  echo "$FULL_QUERY_STATEMENT;"
}


##################################################################################
# Attempt to query Element and then output resulting information.
# Arguments:
#   FULL_QUERY_STATEMENT: Element query string 
##################################################################################
function attempt_to_get_element_info() {
  FULL_QUERY_STATEMENT=$1
  # echo -e "\n$FULL_QUERY_STATEMENT"

  # Check if argument (`atomic_number`, `symbol`, or `name`) finds element within database
  ELEMENT_SEARCH_RESULT="$($PSQL_NO_ALIGN "$FULL_QUERY_STATEMENT;" | sed -e "s/|/,/g")"
  # echo "$($PSQL "$FULL_QUERY_STATEMENT;")"
  # echo "$ELEMENT_SEARCH_RESULT"

  if [[ -z $ELEMENT_SEARCH_RESULT ]]; then
    # if not, display couldn't find
    echo "I could not find that element in the database."
  else
    # TODO: refactor to function?
    # If found, display paragraph of element info
    while IFS="," read ATOMIC_NUMBER SYMBOL NAME PTYPE ATOMIC_MASS MELTING_POINT BOILING_POINT; do
      echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $PTYPE, with a mass of $ATOMIC_MASS amu. $NAME has a melting point of $MELTING_POINT celsius and a boiling point of $BOILING_POINT celsius."
    done <<< "$ELEMENT_SEARCH_RESULT"  # here-string operator
  fi
}


##################################################################################
# Attempt to build a query in order to find and then output resulting information
# of given Element value.
# Arguments:
#   ELEMENT_TO_FIND: Element atomic number, symbol, or name value to search for. 
##################################################################################
function main() {
  ELEMENT_TO_FIND=$1
  # echo -e "\nSearch parameter: $ELEMENT_TO_FIND"

  # Generate query statement for element
  FULL_QUERY_STATEMENT="$(get_query_statement $ELEMENT_TO_FIND)"
  # echo "$FULL_QUERY_STATEMENT;"

  # Query element and provide revelant information
  attempt_to_get_element_info "$FULL_QUERY_STATEMENT"
}

# Gather arguments
parse_arguments "${@}"

# Exit upon success
exit 0
