#!/bin/bash
# run [Neo]vim to search and open some file
if [ -z $EDITOR ] || ! [[ $EDITOR == *"vim" ]]; then
	EDITOR=nvim
fi
$EDITOR -c 'bd! | SearchInHome' _
