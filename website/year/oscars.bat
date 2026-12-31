@echo off

REM *** Oscars - Options ***
REM oscars.bat = Enter the winners in the contest
REM oscars.bat ballots = Continuously download the ballots
REM oscars.bat emails = Download the emails

set OSCARS_HOME=..\..\..\..\Java\Oscars
java -classpath %OSCARS_HOME%/config;%OSCARS_HOME%/bin;%OSCARS_HOME%/lib/* oscars.Oscars %*