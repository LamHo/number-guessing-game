#!/bin/bash

PSQL="psql -X --username=freecodecamp --dbname=number_guess --tuples-only -c"

echo "Enter your username: "
read USER_NAME

# Check if username exist, if not, create a new user
USER=$($PSQL "SELECT username, games_played, best_game FROM users WHERE username='$USER_NAME';")
if [[ $USER ]]
then
  echo "$USER" | while read USERNAME BAR GAMES_PLAYED BAR BEST_GAME
  do
    echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."        
  done
  
else
  # create the user
  INSERT_USER_RESULT=$($PSQL "INSERT INTO users(username) VALUES('$USER_NAME')")
  if [[ $INSERT_USER_RESULT == 'INSERT 0 1' ]]
  then
    echo "Welcome, $USER_NAME! It looks like this is your first time here."
  fi
fi

# Start game
# Generate a random number between 1 and 1000
SECRET_NUMBER=$(( (RANDOM % 1000) + 1 ))

echo "Guess the secret number between 1 and 1000:"
read GUESSED_NUMBER
GUESSED_TIME=1
while [[ ! "$GUESSED_NUMBER" =~ ^[0-9]+$ ]]; do
  echo "That is not an integer, guess again:"
  read GUESSED_NUMBER
done

while [ "$GUESSED_NUMBER" -ne "$SECRET_NUMBER" ]; do
  if [ "$GUESSED_NUMBER" -gt "$SECRET_NUMBER" ]; then
    echo "It's lower than that, guess again:"
    read GUESSED_NUMBER
    ((GUESSED_TIME+=1))
  else
    echo "It's higher than that, guess again:"
    read GUESSED_NUMBER
    ((GUESSED_TIME+=1))
  fi
done

echo "You guessed it in $GUESSED_TIME tries. The secret number was $SECRET_NUMBER. Nice job!"

# update database
UPDATE_GAMES_PLAYED=$($PSQL "UPDATE users SET games_played = games_played + 1 WHERE username='$USER_NAME';")
if [ -z "$BEST_GAME" ] || [ "$GUESSED_TIME" -lt "$BEST_GAME" ]; then
  UPDATE_BEST_GAME=$($PSQL "UPDATE users SET best_game = $GUESSED_TIME WHERE username='$USER_NAME';")
fi
