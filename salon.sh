#! /bin/bash

PSQL="psql --username=freecodecamp --dbname=salon -t --no-align -q -c"

WELCOME () {

if [[ "$1" ]]
then
  echo -e "\n$1"
else
  echo -e "\n~~~~~ MY SALON ~~~~~"
  echo -e "\nWelcome to My Salon, how can I help you?"
fi

SERVICES=$($PSQL "SELECT service_id, name FROM services")

echo "$SERVICES" | while IFS="|" read SERVICE_ID SERVICE_NAME
do
  echo "$SERVICE_ID) $SERVICE_NAME"
done
read SERVICE_ID_SELECTED
BOOK_APPOINTMENT "$SERVICE_ID_SELECTED"
}


BOOK_APPOINTMENT () {
SERVICE_ID_SELECTED=$1
IS_SERVICE_AVAILABLE=$($PSQL "SELECT name FROM services WHERE service_id='$SERVICE_ID_SELECTED'")

if [[ -z $IS_SERVICE_AVAILABLE ]]
then
  WELCOME "I could not find that service. What would you like today?"
else
  echo -e "\nWhat's your phone number?"
  read CUSTOMER_PHONE

  IS_CUSTOMER_NAME_REGISTERED=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE'")
  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED")
  if [[ -z $IS_CUSTOMER_NAME_REGISTERED ]]
  then
    echo -e "\nI don't have a record for that phone number, what's your name?"
    read CUSTOMER_NAME
    echo -e "\nWhat time would you like your $SERVICE_NAME, $CUSTOMER_NAME?"
    read SERVICE_TIME
    NEW_CUSTOMER=$($PSQL "INSERT INTO customers (phone, name) VALUES ('$CUSTOMER_PHONE', '$CUSTOMER_NAME') ")
    NEW_CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
    NEW_APPOINTMENT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES ($NEW_CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")
    
    echo -e "I have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
    else
      echo -e "\nWhat time would you like your $SERVICE_NAME, $IS_CUSTOMER_NAME_REGISTERED?"
      read SERVICE_TIME
      EXISTING_CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
      NEW_APPOINTMENT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES ($EXISTING_CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")
      echo -e "I have put you down for a $SERVICE_NAME at $SERVICE_TIME, $IS_CUSTOMER_NAME_REGISTERED."
    fi
    fi
}

WELCOME