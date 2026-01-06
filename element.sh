#!/bin/bash

if [[ -z $1 ]]; then
  echo "Please provide an element as an argument."
  exit 0
fi

PSQL='psql -X --username=freecodecamp --dbname=periodic_table -t --no-align -c'

ARG="$1"
WHERE=""

# If the argument is a number, search by atomic_number
if [[ $ARG =~ ^[0-9]+$ ]]; then
  WHERE="e.atomic_number = $ARG"
else
  # Otherwise search by symbol OR name (case-insensitive exact match)
  WHERE="LOWER(e.symbol) = LOWER('$ARG') OR LOWER(e.name) = LOWER('$ARG')"
fi

RESULT=$($PSQL "
SELECT e.atomic_number, e.name, e.symbol, t.type, p.atomic_mass, p.melting_point_celsius, p.boiling_point_celsius
FROM elements e
JOIN properties p USING(atomic_number)
JOIN types t USING(type_id)
WHERE $WHERE;
" | sed 's/^ *//;s/ *$//')

if [[ -z $RESULT ]]; then
  echo "I could not find that element in the database."
  exit 0
fi

IFS="|" read -r ATOMIC_NUMBER NAME SYMBOL TYPE MASS MELT BOIL <<< "$RESULT"

echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELT celsius and a boiling point of $BOIL celsius."
# element lookup script
# refactor schema
# cleanup complete
