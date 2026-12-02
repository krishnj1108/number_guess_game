#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

GUESS_LOOP() {
  while [[ $GUESS -ne $RAND_NUM ]]
  do
    if [[ ! $GUESS =~ [0-9]+ ]]
    then
      ((NUM_GUESS++))
      echo "That is not an integer, guess again:"
      read GUESS
    elif [[ $GUESS -gt $RAND_NUM ]]
    then
      ((NUM_GUESS++))
      echo "It's lower than that, guess again:"
      read GUESS
    else
      ((NUM_GUESS++))
      echo "It's higher than that, guess again:"
      read GUESS
    fi
  done
}

RAND_NUM=$(($RANDOM % 1000 + 1))
echo "Enter your username:"
read USERNAME
USER_CHECK=$($PSQL "select * from user_info where name='$USERNAME'")
if [[ -z $USER_CHECK ]]
then
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  echo "Guess the secret number between 1 and 1000:"
  read GUESS

  NUM_GUESS=1
  GUESS_LOOP

  INSERT_CHECK=$($PSQL "insert into user_info(name, games_played, best_game) values('$USERNAME', 1, $NUM_GUESS);")

  echo "You guessed it in $NUM_GUESS tries. The secret number was $RAND_NUM. Nice job!"

else

  IFS="|" read GAMES_PLAYED BEST_GAME < <(echo $($PSQL "select games_played, best_game from user_info where name='$USERNAME'"))
  echo $GAMES_PLAYED
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
  echo "Guess the secret number between 1 and 1000:"
  read GUESS

  NUM_GUESS=1
  GUESS_LOOP

  UPDATE_GAME_COUNT=$($PSQL "update user_info set games_played=games_played+1 where name='$USERNAME'")
  if [[ $NUM_GUESS -lt $BEST_GAME ]]
  then
    UPDATE_BEST_GAME=$($PSQL "update user_info set best_game=$NUM_GUESS where name='$USERNAME'")
  fi

  echo "You guessed it in $NUM_GUESS tries. The secret number was $RAND_NUM. Nice job!"

fi
