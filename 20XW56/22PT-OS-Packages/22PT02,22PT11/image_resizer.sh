display_menu()
	{
		echo "Image Format Converter and resizer."
		echo "The following options are available in it."
		echo "1. Convert PNG to JPEG."
		echo "2. Convert JPEG to PNG."
		echo "3. Reduce the image size."
		echo "4. To Exit."
	}
	valid_file()
	{
		file="$1"
		if [[ ! -e "$file" ]] ; then
			echo "Error: File $file does not exist."
			return 1
		fi
	}
	valid_file_extn()
	{
		file="$1"
		allowed_extn="$2"
		file_extn="${file##*.}"
		if [ "$file_extn" != "$allowed_extn" ] ; then
			echo "Invalid file extension. Expected $allowed_extn file."
			return 1
		fi
	}
	avail_images()
	{
		read -p "Enter the absolute path of the directory:" dirc
        	if [ -d "$dirc" ] ; then
                	cd "$dirc"
                	echo "Changed directory to: $dirc"
        	else
                	echo "The entered directory does not exist."
        	fi
		echo "Available image files in the current directory are:"
		for i in *.{png,jpeg,jpg} ; do
			[ -e "$i" ] || continue
			echo "$i"
		done
	}
	convert_png_jpeg()
	{
		avail_images
		read -p "Enter the input PNG file name with extension:" s_file
		read -p "Enter the output JPEG file name with extension:" o_file
		if valid_file "$s_file" && valid_file_extn "$s_file" "png"  ; then
			convert "$s_file" "$o_file"
			echo "Successfully converted!"
			read -p "Press Enter to continue ..."
		else
			echo "Failed to convert."
			read -p "Press Enter to continue..."
		fi 
	}
	convert_jpeg_png()
	{
		avail_images
		read -p "Enter the input JPEG file name with extension:" s_file
		read -p "Enter the output PNG file name with extension: " o_file
		if valid_file "$s_file" && valid_file_extn "$s_file" "jpeg"  ; then
			convert "$s_file" "$o_file"
			echo "Successfully converted!"
			read -p "Press Enter to continue ..."
		else
			echo "Failed to convert."
			read -p "Press Enter to continue ..."
		fi
	}
	image_resize_jpeg()
	{
		avail_images
                read -p "Enter the input JPEG file name with extension:" s_file
                if  valid_file "$s_file" && valid_file_extn "$s_file" "jpeg" ; then
                        echo "Dear $uname the file will now be changed permanently to the specified size."
			echo "The total bytes of the file is:"
			du -h "$s_file" | awk -F ' ' '{print $1}'
			open "$s_file"
			read -p "Enter the file size that you want to compress to:" num
			jpegoptim --size=$num "$s_file"
                        echo "Successfully converted!"
                        read -p "Press Enter to continue ..."
			echo "After modificaion the file size is:"
			du -h "$s_file" | awk -F ' ' '{print $1}'
			open "$s_file"
                else
                        echo "Failed to convert."
                        read -p "Press Enter to continue ..."
                fi
	}
	while true ; do
		display_menu
		read -p "Enter your choice:" opt
		case $opt in
			1)
				 convert_png_jpeg
			;;
			2)
				convert_jpeg_png
			;;
			3)
				image_resize_jpeg
			;;
			4)
				echo "Thank you for using our shell."
				exit 0
			;;
			*)
				echo "You have entered an invalid choice. Please try again."
				echo "The end."
		esac
	done

