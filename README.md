<a name="readme-top"></a>

# Lab 8: PowerShell Database Loader

Introduction

Lab 8 is translation of Lab 5 from Python to PowerShell. You are provided a file containing person registration records. Each record contains information about the person and the coures in which they are registered. You are to take this information and create two tables in a database using PowerShell and SQLite3.

The input file is in Comma Separated Values format (CSV) and the output is a SQLite3 database. Support for SQLite3 is added from a DLL obtained from sqlite.org and placed in your private repo (see below).
Requirements

Your PowerShell script shall be named dbload.ps1, located in the root of your repo and be marked executable.

Usage: ./dbload.ps1 INPUTCSV OUTPUTDB

Your PowerShell script shall read CSV file INPUTCV and create a SQLite3 database OUTPUTDB. In that database you will create two tables courses and people with the following attributes (please use these exact names and data types and see the CREATE statements below):

courses
	id (text)
	subjcode (text)
	coursenumber (text)
	termcode (text)

people
	id (text primary key unique)
	lastname (text)
	firstname (text)
	email (text)
	major (text)
	city (text)
	state (text)
	zip (text)

A sample input CSV file is in your repo, called peopleregs.csv. Inspect it carefully to learn where the fields are located. Note the column headings. The following is true about all input files you will need to process:

    The field separator character is a comma. Double quote marks are used to enclose strings with imbedded spaces.

    There is one record for each course registration and there may be more than one registration per person.

    The person information is duplicated for each course registration by that person.

    Two fields in the CSV file require explanation:

        Use the wnumber field in the CSV file as the ID field in both tables

        The course field ($row.course) in the CSV file is composed of the subject code and the course number.

    To process the CSV file, do this:

try {
    $csv = import-csv $args[0] -delimiter "," 
}
catch {
    write-host ("Error opening CSV file: $_")
    exit 1
}

	$args[0] is the first argument on the commandline, the name of the CSV file

    When writing your code, open the database with these PowerShell statements:

try {
	Add-Type -Path "dlls/System.Data.SQLite.dll"   
	$con = New-Object -TypeName System.Data.SQLite.SQLiteConnection
	$con.ConnectionString = "Data Source=$($args[1])" 
	$con.Open()
}
catch {
	write-host("Error opening database file: $_")   
	exit 1
}

	This Add-Type statement adds the SQLite3 functionality to PowerShell
	This DLL is provided for you in your repo in the dlls/ folder
	The name of the output database file is obtained from the commandline arguments
	This prints an appropriate error message if any of the above commands fail
	$_ is the current error

    How to DROP the two tables and CREATE the people and courses tables in SQLite3:

$transaction = $con.BeginTransaction("create")

$sql = $con.CreateCommand()
$sql.CommandText = 'DROP table if exists people'
[void]$sql.ExecuteNonQuery()

$sql = $con.CreateCommand()
$sql.CommandText = 'DROP table if exists courses'
[void]$sql.ExecuteNonQuery()

$sql.CommandText = 'CREATE table courses'
   (id text, subjcode text, coursenumber text, termcode text);'
[void]$sql.ExecuteNonQuery()

$sql = $con.CreateCommand()
$sql.CommandText = 'CREATE table people (id text primary key unique,
  lastname text, firstname text, major text,
  email text, city text, state text, zip text);'
[void]$sql.ExecuteNonQuery()

[void]$transaction.Commit()

    To insert a record into the people table, use this code, and create similar code for the courses table (without the "or REPLACE" clause).

$transaction = $con.BeginTransaction("addpersontransaction") 
$sql.CommandText = "INSERT or REPLACE into people                  			(id,firstname,lastname,email,major,city,state,zip)
   values(@id,@firstname,@lastname,@email,@major,@city,@state,@zip);" 
[void]$sql.Parameters.AddWithValue("@id", $row.wnumber)   
[void]$sql.Parameters.AddWithValue("@firstname", $row.firstname)
[void]$sql.Parameters.AddWithValue("@lastname", $row.lastname)
[void]$sql.Parameters.AddWithValue("@email", $row.email)
[void]$sql.Parameters.AddWithValue("@major", $row.major)
[void]$sql.Parameters.AddWithValue("@city", $row.city)
[void]$sql.Parameters.AddWithValue("@state", $row.state)
[void]$sql.Parameters.AddWithValue("@zip", $row.zip)

[void]$sql.ExecuteNonQuery() 

[void]$transaction.Commit() 

	This begins the SQLite3 transaction for a later commit
	Notice the @parameters for each field that must be provided with AddWithValue().
	AddWithValue() supplies the data for each parameter in the INSERT statement
	The id field in the people table is provided from the wnumber field in the CSV file.
	ExecuteNonQuery() executes the SQL command
	Here we commit the changes to the database.

    When inserting into the courses table, you must split the string in the course column into subjcode and coursenumber. Say a row contains "CS 3030" in the course field. The subjcode is CS and coursenumber is 3030. Extract the two fields using split(" "):

$s = $row.course.split(" ")   

	$s[0] = "CS"
	$s[1] = "3030"
Hints

Suggested logic (and this is not the only way it could be done):

    Issue an appropriate usage message and exit(1) if the user did not specify both the input CSV file and the output database file.

    Read the CSV file using import-csv in a try/catch block. and print the exception and exit(1) if an error occurs.

    Open the database using try/catch and print the exception and exit(1) if an error occurs

    Drop the two tables people and courses from the database if they exist and then create them.

    For each record in the CSV file (using foreach ($row in $csv) {…​}):

        insert or replace the person record into the people table.

        insert the course record into the courses table

    exit(0) after all records have been added to the database

    Add comments to document your logic.

    Lab 5 required that you skip the first record (the header record) in the CSV file. This is not required for this lab because PowerShell skips it for you.

Clone your private repo on github.com

In the assignment module in Canvas, find the link to the Canvas page entitled "Clone your Lab 8 Repo", click on it and follow the instructions.
Copy your private repo down to your Linux system

 git clone https://github.com/cowancs3030<SEMESTER>/lab8-YOURGITHUBUSERNAME
 cd lab8-YOURGITHUBUSERNAME

Write and test dbload.ps1 in the root of your repo folder
	Touch nothing else in your repo except for your dbload.ps1 file.

Fire up your favorite text editor, and update the header:

#!/usr/bin/env pwsh
# (Your name)
# Lab 8 - PowerShell Database Loader
# CS 3030 - Scripting Languages

(add your celestial code here)

	Test your program manually using the sample CSV file personregs.csv, BEFORE using cucumber. Cucumber likes to hide important error messages, syntax errors and crashes.

The sqlite3 utility can be used to verify the contents of your database file. Run you script with personregs.csv, creating test.db and then execute these commands to examine the contents of test.db.

./dbload.ps1 personregs.csv test.db 
sqlite3 test.db ".schema" 
sqlite3 test.db -header "select * from people limit 10;" 
sqlite3 test.db -header "select * from courses limit 10;" 

	Execute your dbload.ps1 with the sample CSV file and create database test.db
	Display the CREATE TABLE entries from test.db
	Display 10 records in the people table with a column header
	Display 10 records from the courses table with a column header

After you are convinced your code is correct, run cucumber to verify your progress:

cucumber

	cucumber randomly generates testfiles so you will want to run cucumber many, many times to verify your script’s operation.
Submit your assignment code for grading

Remember, you must push your script in your private repo to github.com to receive any points, for all assignments in this course:

git add dbload.ps1
git commit -m"COMMIT MESSAGE"
git push origin master

Files created for this lab

    dbload.ps1

Grading

Here is how you earn points for this assignment:
FEATURES 	POINTS

Must-Have Features

Script is named correctly and found in the root folder of your private repo
	

5

Script is executable
	

5

Required Features

Script prints a “Usage:” statement and exits rc=1 if either the INPUTCSV or OUTPUTDB files are not specified on the commandline
	

10

Script prints an error message containing the word “Error” and exits rc=1 if the INPUTCSV file cannot be opened
	

15

Script prints an error message containing the word “Error” and exits rc=1 if the OUTPUTDB file cannot be opened
	

15

Script exits rc=0 on successful completion
	

10

Script correctly defines the people table in the database
	

30

Script correctly defines the courses table in the database
	

30

Script adds the right number of people to the people table
	

40

Script adds the right number of courses to the courses table
	

40

Script add the correct person data to the people table
	

50

Script adds the correct courses data to the courses table
	

50

Grand Total
	

300

To mark your dbload.ps1 file as executable, use the chmod command. Here’s how you can do it:

chmod +x dbload.ps1

This command gives execute permissions to the file. After running it, try executing your script again:

./dbload.ps1 INPUTCSV OUTPUTDB

This should allow you to run the file without the "Permission denied" error.
You said:
bell@BellLaptop:~$ cd lab8-bell-kevin
bell@BellLaptop:~/lab8-bell-kevin$ ./dbload.ps1 INPUTCSV OUTPUTDB
bash: ./dbload.ps1: Permission denied
bell@BellLaptop:~/lab8-bell-kevin$ chmod +x dbload.ps1
bell@BellLaptop:~/lab8-bell-kevin$ ./dbload.ps1 INPUTCSV OUTPUTDB
Error opening CSV file: Could not find file '/home/bell/lab8-bell-kevin/INPUTCSV'.
bell@BellLaptop:~/lab8-bell-kevin$ 
ChatGPT said:
ChatGPT

The error message indicates that the script couldn't find the INPUTCSV file. This happened because INPUTCSV is a placeholder in the usage example. You need to replace it with the actual name of your CSV file, likely peopleregs.csv based on your instructions.

Try running the script again like this:

./dbload.ps1 peopleregs.csv test.db

This assumes:

    Your input CSV file is named peopleregs.csv.
    You want the output database file to be named test.db.


--------------------------------------------------------------------------------------------------------------------------
== We're Using GitHub Under Protest ==

This project is currently hosted on GitHub.  This is not ideal; GitHub is a
proprietary, trade-secret system that is not Free and Open Souce Software
(FOSS).  We are deeply concerned about using a proprietary system like GitHub
to develop our FOSS project. I have a [website](https://bellKevin.me) where the
project contributors are actively discussing how we can move away from GitHub
in the long term.  We urge you to read about the [Give up GitHub](https://GiveUpGitHub.org) campaign 
from [the Software Freedom Conservancy](https://sfconservancy.org) to understand some of the reasons why GitHub is not 
a good place to host FOSS projects.

If you are a contributor who personally has already quit using GitHub, please
email me at **bellKevin@pm.me** for how to send us contributions without
using GitHub directly.

Any use of this project's code by GitHub Copilot, past or present, is done
without our permission.  We do not consent to GitHub's use of this project's
code in Copilot.

![Logo of the GiveUpGitHub campaign](https://sfconservancy.org/img/GiveUpGitHub.png)

<p align="right">(<a href="#readme-top">back to top</a>)</p>
