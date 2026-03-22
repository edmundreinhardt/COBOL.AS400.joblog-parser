##############################################################################
# AS/400 Job Log Parser - Build Rules for TOBi
# Copyright (c) 2011-2026 tigo
# MIT License
##############################################################################

##############################################################################
# DDS Source - Physical and Display Files
##############################################################################

# Physical Files
JOBLOGQ.FILE: JOBLOGQ.PF

JOBLOGF.FILE: JOBLOGF.PF

JOBLOGFD.FILE: JOBLOGFD.PF

# Display Files
MAINSCREEN.FILE: MAINSCREEN.DSPF

MSFLSCREEN.FILE: MSFLSCREEN.DSPF JOBLOGF.FILE

WNDSCREEN.FILE: WNDSCREEN.DSPF JOBLOGFD.FILE

##############################################################################
# RPG Source - SQL RPG Programs
##############################################################################

# RPG Programs
PARSER.PGM: PARSER.SQLRPGLE JOBLOGQ.FILE JOBLOGF.FILE JOBLOGFD.FILE

##############################################################################
# COBOL Source - ILE COBOL Programs
##############################################################################

# COBOL Programs
MAINJ400A.PGM: MAINJ400A.CBL MAINSCREEN.FILE JOBPROMPT.PGM

MSFL.PGM: MSFL.CBL MSFLSCREEN.FILE JOBLOGF.FILE

WND.PGM: WND.CBL WNDSCREEN.FILE JOBLOGFD.FILE

##############################################################################
# CL Source - Control Language Programs
##############################################################################

# CL Programs
PARSERDO.PGM: PARSERDO.CLP PARSER.PGM JOBLOGQ.FILE

JOBPROMPT.PGM: JOBPROMPT.CLP

MAKE.PGM: MAKE.CLP

MAKEFILE.PGM: MAKEFILE.CLP

##############################################################################
# CMD Source - Command Definitions
##############################################################################

# Commands
MAKECMD.CMD: MAKECMD.CMD MAKEFILE.PGM

# Made with Bob
