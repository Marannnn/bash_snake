#!/bin/bash

##### MAP 
MAP_TILE=" "
MAP_ROWS=10
MAP_COLUMNS=20

MENU_ACTIVE=1
END_GAME=0

##### PLAYER
PLAYER_TILE="+"
# BODY
BODY_TILE="0"

# DIRECTIONS = RIGHT, LEFT, RIGHT, UP, DOWN
LAST_DIRECTION="RIGHT"


##### POINT
POINT_TILE="*"


##### TEXT COLOR
# https://stackoverflow.com/questions/13054973/colorizing-text
BORDER_COLOR=$(tput setaf 7)  #this should be white
PLAYER_COLOR=$(tput setaf 2) # green like a snake  
FOOD_COLOR=$(tput setaf 1) #this should be red
TEXT_COLOR=$(tput setaf 7) # cyan
SCORE_COLOR=$(tput setaf 3) # yellow




##### FUNCS #####
abs() {
	if [ $1 -lt 0 ]; then
		echo $((-$1))
	else
		echo $1
	fi
}

calculate_grid_index() {
	row=$1
	column=$2
	absolute=$(abs $((1-$row)))
	grid_index=$((
		$((
			($absolute*$MAP_COLUMNS)
				+$column
		))
	))
	echo $grid_index
}

calculate_rows_columns() {
	index=$1

	if (( $index % $MAP_COLUMNS == 0 )); then
		column=$MAP_COLUMNS
	else
		column=$((
			$index % $MAP_COLUMNS
		))
	fi
	row=$((
		($index-$column)
			/($MAP_COLUMNS)
		+1
	))
	echo $row
	echo $column
}

spawn_point() {
	while (( 0 == 0 )); do
		random_row=$((1 + $RANDOM % $MAP_ROWS))
		random_column=$((1 + $RANDOM % $MAP_COLUMNS))
		index=$(calculate_grid_index $random_row $random_column)

		for ((part=${#BODY[@]};part>0;part--)); do
			if (( $index == ${BODY[$part]} )); then
				continue
			fi
		done

		{
			read -r row
			read -r column
		} <<< "$(calculate_rows_columns $index)"

		echo $index
		echo $row
		echo $column
		break
	done
}




##### MENU #####
while [ MENU_ACTIVE=1 ]; do

	PLAYER_POS_ROW=$((1 + $RANDOM % $MAP_ROWS))
	PLAYER_POS_COLUMN=$((1 + $RANDOM % $MAP_COLUMNS))
	PLAYER_POS_INDEX=$(calculate_grid_index $PLAYER_POS_ROW $PLAYER_POS_COLUMN)

	#BODY=$PLAYER_POS_INDEX

	POINT_INDEX=0
	POINT_ROW=0
	POINT_COLUMN=0

	for((part=${#BODY[@]};part>1;part--)); do
		unset BODY[$part]
	done

	SCORE=0


	clear
	read -n 1 -p "press y to play: " input
	case $input in
		"y")
			;;
		"Y")
			;;
		*)
			continue
			;;
	esac


	##### MAP INICIALIZATION #####

	## point inicialization
	{
		read -r index
		read -r row
		read -r column
	} <<< $(spawn_point)
	POINT_INDEX=$index
	POINT_ROW=$row
	POINT_COLUMN=$column


	#
	PLAYER_POS_INDEX=$(calculate_grid_index $PLAYER_POS_ROW $PLAYER_POS_COLUMN)

	BODY[1]=$PLAYER_POS_INDEX
	BODY[2]=$PLAYER_POS_INDEX

	## map
	for ((index=1;index<=$MAP_ROWS*$MAP_COLUMNS;index++)) do
			if (( $index == $PLAYER_POS_INDEX  )); then
				grid_map[$index]=$PLAYER_TILE
				continue
			elif (( $index == $POINT_INDEX )); then
				grid_map[$index]=$POINT_TILE
				continue
			fi
			grid_map[$index]=$MAP_TILE
	done

	# HIDE THE CURSOR (https://devhints.io/ansi-hide-cursor)
	trap 'printf "\033[?25h"' EXIT
	printf '\033[?25l'

	while [ $END_GAME=0 ]; do
		grid_map[$PLAYER_POS_INDEX]=$MAP_TILE

		## PROCESS BODY MOVEMENT

		for ((part=${#BODY[@]};part>0;part--)) do
			if (( $part == 1 )); then
				continue
			fi
			if (( $part == ${#BODY[@]} )); then
				grid_map[${BODY[$part]}]=$MAP_TILE
			fi

			BODY[$part]=${BODY[$(($part-1))]}

			grid_map[${BODY[$part]}]=$BODY_TILE
		done

		# input
		sleep 0.08
		read -t 0.004 -n 1 -s key_input 
		clear

		printf "${TEXT_COLOR}SCORE: $SCORE\n"

		case $key_input in
			# UP
			"A")
				if [[ $LAST_DIRECTION != "DOWN" ]]; then
					LAST_DIRECTION="UP"
				fi
				;;

			# DOWN
			"B")
				if [[ $LAST_DIRECTION != "UP" ]]; then
					LAST_DIRECTION="DOWN"
				fi
				;;

			# LEFT
			"D")
				if [[ $LAST_DIRECTION != "RIGHT" ]]; then
					LAST_DIRECTION="LEFT"
				fi
				;;

			# RIGHT
			"C")
				if [[ $LAST_DIRECTION != "LEFT" ]]; then
					LAST_DIRECTION="RIGHT"
				fi
				;;

			esac
				
			case $LAST_DIRECTION in 
					"UP")
						if [[ $LAST_DIRECTION != "DOWN" ]]; then
							if (( $PLAYER_POS_ROW != 1 )); then
								PLAYER_POS_ROW=$(($PLAYER_POS_ROW-1))
							else 
								PLAYER_POS_ROW=$MAP_ROWS
							fi
							LAST_DIRECTION="UP"
						fi
						;;
					"DOWN")
						if [[ $LAST_DIRECTION != "UP" ]]; then
							if (( $PLAYER_POS_ROW != $MAP_ROWS )); then
								PLAYER_POS_ROW=$(($PLAYER_POS_ROW+1))
							else 
								PLAYER_POS_ROW=1
							fi
							LAST_DIRECTION="DOWN"
						fi
						;;
					"LEFT")
						if [[ $LAST_DIRECTION != "RIGHT" ]]; then
							if (( $PLAYER_POS_COLUMN != 1 )); then
								PLAYER_POS_COLUMN=$(($PLAYER_POS_COLUMN-1))
							else
								PLAYER_POS_COLUMN=$MAP_COLUMNS
							fi
							LAST_DIRECTION="LEFT"
						fi
						;;
					"RIGHT")
						if [[ $LAST_DIRECTION != "LEFT" ]]; then
							if (( $PLAYER_POS_COLUMN != $MAP_COLUMNS )); then
								PLAYER_POS_COLUMN=$(($PLAYER_POS_COLUMN+1))
							else
								PLAYER_POS_COLUMN=1
							fi
							LAST_DIRECTION="RIGHT"
						fi
						;;
			esac

		# new player tile position
		PLAYER_POS_INDEX=$(calculate_grid_index $PLAYER_POS_ROW $PLAYER_POS_COLUMN)
		BODY[1]=$PLAYER_POS_INDEX
		if [[ ${grid_map[$PLAYER_POS_INDEX]} == $BODY_TILE ]]; then
			break;
		fi
		grid_map[$PLAYER_POS_INDEX]=$PLAYER_TILE

		### BODY COLLISION
		for ((part=${#BODY[@]};part>0;part--)); do
			part_index=${BODY[$part]}
			body_length=${#BODY[@]}

			if (( $part_index == $POINT_INDEX )); then
				SCORE=$(($SCORE+1))
				{
					read -r index
					read -r row
					read -r column
				} <<< $(spawn_point)
				POINT_INDEX=$index
				POINT_ROW=$row
				POINT_COLUMN=$column

				grid_map[$POINT_INDEX]=$POINT_TILE


				##### BODY
				BODY[$(($body_length+1))]=${BODY[$(($body_length-1))]}
			fi
		done


		# RENDERING
		
		for ((index=1;index<=$(($MAP_COLUMNS + 2));index++)); do
			printf "${BORDER_COLOR}_"
		done
		printf "\n"
		for ((index=1;index<=${#grid_map[@]};index++)); do
			if (( $index % $MAP_COLUMNS == 1 )); then
				printf "${BORDER_COLOR}|"
			fi

			if [[ ${grid_map[$index]} == "*" ]]; then
				printf "${FOOD_COLOR}${grid_map[$index]}"
				continue
			fi

			printf "${PLAYER_COLOR}${grid_map[$index]}"

			if (( $index % $MAP_COLUMNS == 0 )); then
				printf "${BORDER_COLOR}|\n"
			fi
		done
		for ((index=1;index<=$(($MAP_COLUMNS + 2));index++)); do
			printf "${BORDER_COLOR}‾"
		done

	done

	clear
	printf "${TEXT_COLOR}"
	printf "YOU LOST!\n\nYOUR SCORE IS: $SCORE\n\nThanks for playing :)\n\n"
	read -n 1 -p "Press Y to get back into the menu or L to leave: " input
	case $input in
		"y")
			continue
			;;
		"Y")
			continue
			;;
		"l")
			reset
			exit
			;;
		"L")
			reset
			exit
			;;
		*)
			;;
	esac
done

