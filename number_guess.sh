#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

# Generate random number between 1 and 1000
SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))

echo "Enter your username:"
read USERNAME

# Check if user exists
USER_DATA=$($PSQL "SELECT username, games_played, best_score FROM users WHERE username = '$USERNAME'")

if [[ -z $USER_DATA ]]
then
  # New user
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  INSERT_USER_RESULT=$($PSQL "INSERT INTO users(username, games_played, best_score) VALUES('$USERNAME', 0, 0)")
  GAMES_PLAYED=0
  BEST_SCORE=0
else
  # Existing user
  IFS="|" read USERNAME GAMES_PLAYED BEST_SCORE <<< "$USER_DATA"
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_SCORE guesses."
fi

echo "Guess the secret number between 1 and 1000:"
read GUESS
NUMBER_OF_GUESSES=1

# Validate input is an integer
while [[ ! $GUESS =~ ^[0-9]+$ ]]
do
  echo "That is not an integer, guess again:"
  read GUESS
done

# Game loop
while [[ $GUESS -ne $SECRET_NUMBER ]]
do
  if [[ $GUESS -gt $SECRET_NUMBER ]]
  then
    echo "It's lower than that, guess again:"
  else
    echo "It's higher than that, guess again:"
  fi
  read GUESS
  NUMBER_OF_GUESSES=$((NUMBER_OF_GUESSES + 1))
  
  # Validate input is an integer
  while [[ ! $GUESS =~ ^[0-9]+$ ]]
  do
    echo "That is not an integer, guess again:"
    read GUESS
  done
done

echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"

# Update database
GAMES_PLAYED=$((GAMES_PLAYED + 1))
if [[ $BEST_SCORE -eq 0 ]] || [[ $NUMBER_OF_GUESSES -lt $BEST_SCORE ]]
then
  BEST_SCORE=$NUMBER_OF_GUESSES
fi

UPDATE_RESULT=$($PSQL "UPDATE users SET games_played = $GAMES_PLAYED, best_score = $BEST_SCORE WHERE username = '$USERNAME'")

