#!/bin/bash 
CONFIG_FILE="$HOME/.sync"

if [[ ! -r "$CONFIG_FILE" ]]; then 
  echo "~/.sync doesnt exist or is not readable"
  exit 1
fi 

if [[ -z $NFS ]]; then
  echo "NFS env var not set" 
  exit 1 
fi

mapfile -t FILES < <(cat "$CONFIG_FILE")

for i in "${FILES[@]}"; do 
  if [[ -d $i ]]; then 
    FOLDER_NAME=${i##*/}
    NFS_FOLDER_PATH="$NFS/$FOLDER_NAME"

    if [[ ! -d $NFS_FOLDER_PATH ]]; then 
      cp -r "$i" "$NFS"

      if [[ $? -ne 0 ]]; then 
        echo "Exited with error code $? of cp"
        exit 1 
      fi
    fi  

    mapfile -t FILES_IN_DIR < <(ls "$i")
    mapfile -t FILES_IN_DIR_TARGET < <(ls "$NFS_FOLDER_PATH") 
    if [[ ${#FILES_IN_DIR[@]} -ne ${#FILES_IN_DIR_TARGET[@]} ]]; then 
      cp -r "$i" "$NFS"

      if [[ $? -ne 0 ]]; then 
        echo "Exited with error code $? of cp"
        exit 1 
      fi 

    else     
      __index=0
      for j in "${FILES_IN_DIR[@]}"; do
        CLIENT_HASH=$(sha1sum "$i/$j" | awk '{print $1}')
        SERVER_HASH=$(sha1sum "$NFS_FOLDER_PATH/${FILES_IN_DIR_TARGET[__index]}" | awk '{print $1}')

        
        if [[ "$CLIENT_HASH" != "$SERVER_HASH" ]]; then
          cp -r "$i/$j" "$NFS_FOLDER_PATH"
        fi
        ((__index++))
      done
    fi

  elif [[ -r $i ]]; then 

    CLIENT_HASH=$(sha1sum "$i" | awk '{print $1}')
    SERVER_HASH=$(sha1sum "$NFS${i##*/}" | awk '{print $1}')
    if [[ $CLIENT_HASH != "$SERVER_HASH" ]]; then 
      cp -r "$i" "$NFS"
    fi 

  else
    echo "Unknown Error"
    exit 1
  fi 
done


