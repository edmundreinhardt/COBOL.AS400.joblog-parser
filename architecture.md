# AS/400 Job Log Parser - Architecture Documentation

This document provides a comprehensive overview of the AS/400 Job Log Parser application's architecture, database design, user interface flow, process flows, and deployment topology.

## 1. System Architecture

The AS/400 Job Log Parser is a multi-tier application designed to run on IBM AS/400 (IBM i) systems. It provides functionality to extract, parse, and display job log information from the system's spooled files.

### 1.1 Architecture Overview

```mermaid
flowchart TD
    subgraph "AS/400 Job Log Parser"
        subgraph PL["Presentation Layer"]
            MAINSCREEN["MAINSCREEN (DSPF)"]
            MSFLSCREEN["MSFLSCREEN (DSPF)"]
            WNDSCREEN["WNDSCREEN (DSPF)"]
        end
        
        subgraph BL["Business Logic Layer"]
            MAINJ400A["MAINJ400A (CBL)"]
            MSFL["MSFL (CBL/RPGLE)"]
            WND["WND (CBL)"]
        end
        
        subgraph DPL["Data Processing Layer"]
            PARSER["PARSER (SQLRPGLE)"]
            PARSERDO["PARSERDO (CLP)"]
        end
        
        subgraph DSL["Data Storage Layer"]
            JOBLOGQ["JOBLOGQ (PF)"]
            JOBLOGF["JOBLOGF (PF)"]
            JOBLOGFD["JOBLOGFD (PF)"]
        end
    end
    
    %% Layout direction
    PL --- BL --- DPL --- DSL
```

### 1.2 Component Details

#### 1.2.1 Presentation Layer
The presentation layer consists of three display file components:

- **MAINSCREEN.DSPF**: Initial screen for job selection
  - Collects job information (job name, job number, spool file name)
  - Provides input validation
  - Displays error messages

- **MSFLSCREEN.DSPF**: Subfile display for job log entries
  - Displays parsed job log entries in a scrollable list
  - Shows message IDs, types, severity, dates, times, and program information
  - Provides function keys for navigation (F3=Exit, F17=Top, F18=Bottom)

- **WNDSCREEN.DSPF**: Detail window for viewing message details
  - Pop-up window showing detailed message text
  - Displays full message content for selected entries

#### 1.2.2 Business Logic Layer
The business logic layer consists of three main programs:

- **MAINJ400A.CBL**: Main program
  - Handles user input from MAINSCREEN
  - Validates input parameters
  - Calls PARSERDO to process job log
  - Calls MSFL to display results

- **MSFL.CBL/MSFL.RPGLE**: Subfile handler (available in both COBOL and RPG implementations)
  - Reads parsed job log data from JOBLOGF
  - Populates and manages subfile display
  - Handles user interaction and navigation
  - Calls WND for detail display

- **WND.CBL**: Window handler
  - Displays detailed message information
  - Reads message details from JOBLOGFD
  - Formats and presents message text

#### 1.2.3 Data Processing Layer
The data processing layer consists of:

- **PARSER.SQLRPGLE**: Job log parser
  - Processes raw job log data
  - Extracts message IDs, types, severity, dates, times
  - Parses program information
  - Writes parsed data to JOBLOGF and JOBLOGFD

- **PARSERDO.CLP**: Control language program
  - Executes CPYSPLF command to copy spooled file to database
  - Handles error conditions
  - Calls PARSER to process the data

#### 1.2.4 Data Storage Layer
The data storage layer consists of three physical files:

- **JOBLOGQ.PF**: Temporary storage for raw job log data
  - Single field (LINES) containing raw spooled file data

- **JOBLOGF.PF**: Parsed job log header records
  - Contains message IDs, types, severity, dates, times
  - Stores program information (from/to)

- **JOBLOGFD.PF**: Parsed job log detail records
  - Contains detailed message text
  - Linked to JOBLOGF via sequence number

### 1.3 Integration Points

```mermaid
flowchart LR
    SpooledFiles["AS/400 Spooled Files"] -->|CPYSPLF| Parser["Job Log Parser Components"]
    Parser -->|Write| Database["Application Database Files"]
```

- **AS/400 Spooled Files System**: The application integrates with the IBM AS/400 spooled file system using the CPYSPLF command to extract job log data.
- **Command Processing**: The PARSERDO.CLP program interfaces with the OS/400 command processor to execute system commands.
- **Database Integration**: The application uses native DDS-defined physical files for data storage.

## 2. Database Schema

The application uses three physical files (database tables) to store and process job log data.

### 2.1 Entity-Relationship Diagram

```mermaid
erDiagram
    JOBLOGQ {
        char(132) LINES "Raw job log line content"
    }
    
    JOBLOGF {
        dec(10,0) SEQ PK "Sequence number"
        char(7) MSGID "Message ID"
        char(24) MSGTYP "Message type"
        char(2) MSGSEV "Message severity"
        char(8) MSGDATE "Message date"
        char(8) MSGHORA "Message time"
        char(6) MSGTSEQ "Message time sequence"
        char(10) FROMPGM "From program name"
        char(10) FROMPGMLIB "From program library"
        char(7) FROMPGMINS "From program instruction"
        char(10) MSGTOPGM "To program name"
        char(10) MSGTOPGLIB "To program library"
        char(7) TOPGMINS "To program instruction"
    }
    
    JOBLOGFD {
        dec(10,0) SEQ PK,FK "Sequence number"
        char(132) MSGLINES "Detailed message text"
    }
    
    JOBLOGF ||--|| JOBLOGFD : "has details"
```

### 2.2 Table Definitions

#### 2.2.1 JOBLOGQ (Raw Job Log Data)
This file stores the raw job log data copied from the spooled file.

| Field | Type    | Description                |
|-------|---------|----------------------------|
| LINES | CHAR(132) | Raw job log line content |

#### 2.2.2 JOBLOGF (Job Log Header)
This file stores the parsed job log header information.

| Field       | Type     | Key | Description                      |
|-------------|----------|-----|----------------------------------|
| SEQ         | DEC(10,0)| PK  | Sequence number                  |
| MSGID       | CHAR(7)  |     | Message ID                       |
| MSGTYP      | CHAR(24) |     | Message type                     |
| MSGSEV      | CHAR(2)  |     | Message severity                 |
| MSGDATE     | CHAR(8)  |     | Message date                     |
| MSGHORA     | CHAR(8)  |     | Message time                     |
| MSGTSEQ     | CHAR(6)  |     | Message time sequence            |
| FROMPGM     | CHAR(10) |     | From program name                |
| FROMPGMLIB  | CHAR(10) |     | From program library             |
| FROMPGMINS  | CHAR(7)  |     | From program instruction         |
| MSGTOPGM    | CHAR(10) |     | To program name                  |
| MSGTOPGLIB  | CHAR(10) |     | To program library               |
| TOPGMINS    | CHAR(7)  |     | To program instruction           |

#### 2.2.3 JOBLOGFD (Job Log Detail)
This file stores the detailed message text for each job log entry.

| Field    | Type      | Key | Description                      |
|----------|-----------|-----|----------------------------------|
| SEQ      | DEC(10,0) | PK/FK | Sequence number (links to JOBLOGF) |
| MSGLINES | CHAR(132) |     | Detailed message text            |

### 2.3 Data Flow

```mermaid
flowchart LR
    JOBLOGQ["JOBLOGQ<br>Raw Data"] --> PARSER["PARSER<br>Processing"]
    PARSER --> JOBLOGF["JOBLOGF<br>Header Data"]
    PARSER --> JOBLOGFD["JOBLOGFD<br>Detail Data"]
```

1. Raw job log data is copied from spooled files to JOBLOGQ
2. PARSER processes the raw data and extracts header information
3. Header information is stored in JOBLOGF
4. Detailed message text is stored in JOBLOGFD
5. MSFL and WND programs read from these files to display information

## 3. User Interface Navigation Map

The application has a three-tier user interface structure with a main screen, a list screen, and a detail window.

### 3.1 Screen Flow Diagram

```mermaid
flowchart TD
    subgraph "User Interface Navigation"
        MAINSCREEN["MAINSCREEN (MAINJ400A)\n- Job Selection Screen\n- Enter spool log file name\n- Enter job name\n- Enter job number\n- Enter file number (optional)\n- F3=Exit"]
        
        MSFLSCREEN["MSFLSCREEN (MSFL)\n- Job Log List Screen\n- Displays list of job log entries\n- Shows message IDs, types, severity, dates, times\n- Shows program information\n- X = Select for detail\n- F3=Exit F17=Top F18=Bottom"]
        
        WNDSCREEN["WNDSCREEN (WND)\n- Message Detail Window\n- Displays detailed message text\n- Shows full message content\n- F3=Exit"]
        
        MAINSCREEN -->|"Submit"| MSFLSCREEN
        MSFLSCREEN -->|"Select entry"| WNDSCREEN
        WNDSCREEN -->|"F3=Exit"| MSFLSCREEN
        MSFLSCREEN -->|"F3=Exit"| MAINSCREEN
    end
```

### 3.2 Screen Descriptions

#### 3.2.1 MAINSCREEN (Job Selection)
- **Purpose**: Collect job information to retrieve job log
- **Fields**:
  - Spool log file name (default: QPJOBLOG)
  - Job name
  - Job number
  - File number (optional)
- **Function Keys**:
  - F3: Exit
- **Validation**:
  - Required fields are highlighted if missing
  - Error messages displayed for invalid input

#### 3.2.2 MSFLSCREEN (Job Log List)
- **Purpose**: Display parsed job log entries
- **Fields**:
  - SEQ: Sequence number
  - MSGID: Message ID
  - MSGTYP: Message type
  - MSGSEV: Message severity
  - MSGDATE: Message date
  - MSGHORA: Message time
  - MSGTSEQ: Message time sequence
  - FROMPGM: From program name
  - MSGTOPGM: To program name
  - Additional program information (libraries, instructions)
- **Function Keys**:
  - F3: Exit
  - F17: Go to top
  - F18: Go to bottom
- **Selection**: Enter 'X' next to an entry to view details

#### 3.2.3 WNDSCREEN (Message Detail)
- **Purpose**: Display detailed message text
- **Fields**:
  - MSGID: Message ID (header)
  - MSGLINES: Detailed message text (multiple lines)
- **Function Keys**:
  - F3: Exit

### 3.3 Decision Points

1. **Job Selection**:
   - If required fields are missing, display error indicators
   - If job or file not found, display error message
   - If successful, proceed to job log list

2. **Job Log Navigation**:
   - If F3 pressed, return to job selection or exit
   - If F17 pressed, go to top of list
   - If F18 pressed, go to bottom of list
   - If entry selected with 'X', display detail window

3. **Detail Window**:
   - If F3 pressed, return to job log list

## 4. Process Flows

### 4.1 Main Process Flow

```mermaid
flowchart LR
    Start["Start Program"] --> CollectInfo["Collect Job Information"]
    CollectInfo --> CopySpool["Copy Spool File Data"]
    CopySpool --> ParseLog["Parse Job Log Data"]
    ParseLog --> DisplayList["Display Job Log List"]
    DisplayList --> DisplaySelection["Display Selection"]
    DisplaySelection --> ViewDetails["View Details"]
```

### 4.2 Job Log Parsing Process

```mermaid
flowchart TD
    CPYSPLF["CPYSPLF Command"] --> ReadRaw["Read Raw Job Log"]
    ReadRaw --> ExtractInfo["Extract Message Information"]
    ExtractInfo --> WriteHeader["Write to JOBLOGF"]
    WriteHeader --> ExtractDetails["Extract Message Details"]
    ExtractDetails --> WriteDetails["Write to JOBLOGFD"]
```

### 4.3 Business Logic Implementation

#### 4.3.1 Job Selection and Validation
1. User enters job information in MAINSCREEN
2. MAINJ400A validates input:
   - Check for required fields (spool file name, job name, job number)
   - Display error indicators if fields are missing
3. If valid, call PARSERDO to process job log

#### 4.3.2 Job Log Processing
1. PARSERDO executes CPYSPLF command to copy spooled file to JOBLOGQ
2. PARSERDO handles error conditions:
   - Job not found
   - File not found in job
   - Missing file number
3. If successful, PARSERDO calls PARSER to process the data
4. PARSER reads raw data from JOBLOGQ
5. PARSER extracts message information and writes to JOBLOGF and JOBLOGFD
6. Control returns to MAINJ400A

#### 4.3.3 Job Log Display
1. MAINJ400A calls MSFL to display job log entries
2. MSFL reads data from JOBLOGF
3. MSFL populates subfile with job log entries
4. User navigates through entries using function keys
5. User selects an entry for detailed view

#### 4.3.4 Detail Display
1. MSFL calls WND with selected entry's sequence number
2. WND reads detailed message text from JOBLOGFD
3. WND displays message details in a window
4. User returns to job log list

## 5. Deployment Topology

### 5.1 Hardware/Software Infrastructure

```mermaid
flowchart TD
    subgraph "IBM AS/400 (IBM i) System - V5R3M0"
        subgraph "OS/400 Components"
            CL["CL Programs"]
            CMD["Commands"]
        end
        
        subgraph "Database Components"
            PF["Physical Files (PF)"]
            LF["Logical Files (LF)"]
            SQL["SQL"]
        end
        
        subgraph "Spooled File System"
            OQ["Output Queues"]
            JL["Job Logs"]
            CPYSPLF["CPYSPLF Command"]
        end
        
        subgraph "Development Components"
            COBOL["COBOL"]
            RPG["RPG"]
            CLP["CL"]
            DDS["DDS"]
        end
        
        subgraph "Runtime Components"
            PO["Program Objects"]
            FO["File Objects"]
            CO["Command Objects"]
        end
        
        subgraph "User Interface"
            DF["Display Files"]
            SF["Subfiles"]
            WIN["Windows"]
        end
    end
```

### 5.2 Deployment Components

#### 5.2.1 Source Components
- **COBOL Programs**: MAINJ400A.CBL, MSFL.CBL, WND.CBL
- **RPG Programs**: MSFL.RPGLE, PARSER.SQLRPGLE
- **CL Programs**: MAKE.CLP, MAKEFILE.CLP, PARSERDO.CLP
- **Display Files**: MAINSCREEN.DSPF, MSFLSCREEN.DSPF, WNDSCREEN.DSPF
- **Physical Files**: JOBLOGF.PF, JOBLOGFD.PF, JOBLOGQ.PF
- **Command Source**: MAKECMD.CMD

#### 5.2.2 Compiled Objects
- **Programs**: MAINJ400A, MSFL, WND, PARSER, PARSERDO, MAKE, MAKEFILE
- **Display Files**: MAINSCREEN, MSFLSCREEN, WNDSCREEN
- **Physical Files**: JOBLOGF, JOBLOGFD, JOBLOGQ
- **Commands**: MAKECMD

### 5.3 Deployment Process

1. **Source Upload**:
   - Upload source files to AS/400 IFS
   - Copy from IFS to source physical files using CPYFRMSTMF

2. **Build Process**:
   - Compile MAKE CL program
   - Execute MAKE to build all components
   - MAKE prompts for target library
   - MAKE creates all necessary objects in the specified library

3. **Execution**:
   - Call MAINJ400A to start the application
   - Application runs in interactive mode

### 5.4 System Requirements

- **Hardware**: IBM AS/400 (IBM i) system
- **Operating System**: OS/400 V5R3M0 or later
- **Software**: COBOL compiler, RPG compiler, CL compiler
- **Storage**: Minimal (application uses temporary files)
- **Memory**: Standard interactive job memory allocation

## 6. Conclusion

The AS/400 Job Log Parser is a well-structured application that follows traditional IBM i development patterns. It uses a combination of COBOL, RPG, and CL programs to provide a comprehensive solution for viewing and analyzing job logs. The application demonstrates effective use of AS/400 features such as display files, subfiles, and physical files to create a user-friendly interface for job log analysis.

The modular design allows for easy maintenance and potential enhancements. The application could be extended to include additional features such as filtering, searching, or exporting job log data to other formats.