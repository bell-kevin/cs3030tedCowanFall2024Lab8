#!/usr/bin/env pwsh
# Kevin Bell
# PowerShell Database Loader
# Usage: ./dbload.ps1 INPUTCSV OUTPUTDB

# Check command-line arguments
if ($args.Length -ne 2) {
    Write-Host "Usage: ./dbload.ps1 INPUTCSV OUTPUTDB"
    exit 1
}

# Try to read the CSV file
try {
    $csv = Import-Csv -Path $args[0] -Delimiter ","
} catch {
    Write-Host "Error opening CSV file: $_"
    exit 1
}

# Try to open the database
try {
    Add-Type -Path "dlls/System.Data.SQLite.dll"
    $con = New-Object -TypeName System.Data.SQLite.SQLiteConnection
    $con.ConnectionString = "Data Source=$($args[1])"
    $con.Open()
} catch {
    Write-Host "Error opening database file: $_"
    exit 1
}

# Drop existing tables if they exist and create new ones
$transaction = $con.BeginTransaction("create")

$sql = $con.CreateCommand()
$sql.CommandText = 'DROP TABLE IF EXISTS people'
[void]$sql.ExecuteNonQuery()

$sql = $con.CreateCommand()
$sql.CommandText = 'DROP TABLE IF EXISTS courses'
[void]$sql.ExecuteNonQuery()

$sql = $con.CreateCommand()
$sql.CommandText = 'CREATE TABLE people (id TEXT PRIMARY KEY UNIQUE, lastname TEXT, firstname TEXT, email TEXT, major TEXT, city TEXT, state TEXT, zip TEXT);'
[void]$sql.ExecuteNonQuery()

$sql = $con.CreateCommand()
$sql.CommandText = 'CREATE TABLE courses (id TEXT, subjcode TEXT, coursenumber TEXT, termcode TEXT);'
[void]$sql.ExecuteNonQuery()

[void]$transaction.Commit()

# Process each row in the CSV file
foreach ($row in $csv) {
    # Insert or replace person information into the people table
    $transaction = $con.BeginTransaction("addpersontransaction")
    $sql = $con.CreateCommand()
    $sql.CommandText = "INSERT OR REPLACE INTO people (id, firstname, lastname, email, major, city, state, zip) VALUES (@id, @firstname, @lastname, @email, @major, @city, @state, @zip);"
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

    # Split course into subjcode and coursenumber, then insert into courses table
    $s = $row.course -split " "
    $transaction = $con.BeginTransaction("addcoursetransaction")
    $sql = $con.CreateCommand()
    $sql.CommandText = "INSERT INTO courses (id, subjcode, coursenumber, termcode) VALUES (@id, @subjcode, @coursenumber, @termcode);"
    [void]$sql.Parameters.AddWithValue("@id", $row.wnumber)
    [void]$sql.Parameters.AddWithValue("@subjcode", $s[0])
    [void]$sql.Parameters.AddWithValue("@coursenumber", $s[1])
    [void]$sql.Parameters.AddWithValue("@termcode", $row.termcode)
    [void]$sql.ExecuteNonQuery()
    [void]$transaction.Commit()
}

# Close the database connection
$con.Close()

# Exit successfully
exit 0
