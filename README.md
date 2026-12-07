## Unidirectional Syncer 
This script syncs specified files / folders to the server push only and doesn't pull from the server 

## Prerequisites 
A nfs should be setup on the server this is where the script will push the files to. 

## Usage 
Specify the files / folders you would like to be synced in the ~/.sync file like this 


```c++
/path/to/file/to/be/synced
/path/to/folder/to/be/synced
```


This script also takes the path to the nfs folder from an environment variable `$NFS`.
So be sure to set that environment variable

Also set the $NFS=/path/to/the/dir/ 
Yes the last / is necessary

## Structure of the nfs folder 
There is a certain way your nfs folder should be structured the files name should be the same and they shouldn't 
be placed in a sub-folder

Same thing for the folders they shouldn't be placed in a sub-dir in the nfs folder 

## Options 

`-d` to perform a dry run without executing any commands 
`-h` to display the help menu
