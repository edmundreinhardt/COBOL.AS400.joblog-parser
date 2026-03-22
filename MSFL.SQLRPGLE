**FREE
//==============================================================================
// Program Name: MSFL
// 
// @
// devsoftprog.AS400.joblog-parser
// Copyright (c) 2011,2012,2013 tigo
// MIT License (MIT)
// @
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
// THE SOFTWARE.
// @
// change log:
//
// Apr2011
// Oct2025 - Converted from COBOL to Free-format SQLRPGLE
//
//==============================================================================

ctl-opt dftactgrp(*no) actgrp(*caller) option(*srcstmt:*nodebugio);

//==============================================================================
// File declarations
//==============================================================================

// Display file with subfile
dcl-f MSFLSCREEN workstn sfile(RSFL:RELKEY) 
                         indds(indicators) 
                         infds(fileInfo);

// Job log file
dcl-f JOBLOGF    disk    usage(*input) rename(RJOBLOGF:RECFILE);

//==============================================================================
// Data structures
//==============================================================================

// Indicators data structure
dcl-ds indicators qualified;
  Exit           ind pos(3);
  TopKey         ind pos(17);
  BottomKey      ind pos(18);
  SubfileDisplay ind pos(31);
  SubfileControl ind pos(32);
  SubfileEnd     ind pos(33);
  SubfileClear   ind pos(34);
  EndSubfile     ind pos(61);
end-ds;

// File information data structure
dcl-ds fileInfo;
  SFLSTATUS      int(5) pos(401);
end-ds;

//==============================================================================
// Standalone fields
//==============================================================================

dcl-s SEQ1       char(10);
dcl-s COUNTER    packed(10);
dcl-s RELKEY     packed(10) inz(0);
dcl-s END1       packed(10) inz(0);
dcl-s EOF        ind       inz(*Off);

//==============================================================================
// Main procedure
//==============================================================================

dcl-proc Main;
  // Initialize variables
  RELKEY = 0;
  END1 = 0;
  indicators.Exit = *Off;
  
  // Initialize indicators
  indicators.SubfileDisplay = *Off;
  indicators.SubfileControl = *Off;
  indicators.SubfileEnd = *Off;
  indicators.SubfileClear = *On;
  
  // Clear subfile
  write RSFLCTL;
  indicators.SubfileClear = *Off;
  
  // Read first record
  read RECFILE;
  EOF = %eof;
  
  // Load subfile
  dow not EOF;
    // Move fields from input record to subfile record
    RSFL.SEQ = RECFILE.SEQ;
    RSFL.MSGID = RECFILE.MSGID;
    RSFL.MSGTYP = RECFILE.MSGTYP;
    RSFL.MSGSEV = RECFILE.MSGSEV;
    RSFL.MSGDATE = RECFILE.MSGDATE;
    RSFL.MSGHORA = RECFILE.MSGHORA;
    RSFL.MSGTSEQ = RECFILE.MSGTSEQ;
    RSFL.FROMPGM = RECFILE.FROMPGM;
    RSFL.FROMPGMLIB = RECFILE.FROMPGMLIB;
    RSFL.FROMPGMINS = RECFILE.FROMPGMINS;
    RSFL.MSGTOPGM = RECFILE.MSGTOPGM;
    RSFL.MSGTOPGLIB = RECFILE.MSGTOPGLIB;
    RSFL.TOPGMINS = RECFILE.TOPGMINS;
    
    // Increment record counters
    RELKEY += 1;
    END1 += 1;
    
    // Write to subfile
    write RSFL;
    
    // Read next record
    read RECFILE;
    EOF = %eof;
  enddo;
  
  // Set end of subfile indicator
  indicators.SubfileEnd = *On;
  
  // Set initial position
  RELKEY = 1;
  
  // Display screen until user exits
  dow not indicators.Exit;
    ShowScreen();
  enddo;
  
  // Return to caller
  *inlr = *on;
  return;
end-proc;

//==============================================================================
// Procedure to display the screen
//==============================================================================

dcl-proc ShowScreen;
  // Write header and footer
  write HEADER;
  write FOOTER;
  
  // Set indicators for subfile display
  indicators.SubfileControl = *On;
  indicators.SubfileDisplay = *On;
  
  // Set record number
  RSFLCTL.RRN = RELKEY;
  
  // Handle positioning keys
  if indicators.BottomKey = *On;
    RSFLCTL.RRN = END1;
  endif;
  
  if indicators.TopKey = *On;
    RSFLCTL.RRN = 1;
  endif;
  
  // Write control record
  write RSFLCTL;
  
  // Read user input
  read RSFLCTL;
  
  // Reset subfile end indicator
  indicators.EndSubfile = *Off;
  
  // Handle empty subfile
  if END1 = 0;
    indicators.EndSubfile = *On;
  endif;
  
  // Process subfile records
  dow not indicators.EndSubfile;
    ReadSfl();
  enddo;
end-proc;

//==============================================================================
// Procedure to read subfile records
//==============================================================================

dcl-proc ReadSfl;
  // Read next modified record
  readc RSFL;
  
  // Check for end of subfile
  if %eof;
    indicators.EndSubfile = *On;
  else;
    // Process selected record
    if RSFL.OPT = 'X';
      // Clear option field
      RSFL.OPT = ' ';
      update RSFL;
      
      // Save sequence number
      SEQ1 = RSFL.SEQ;
      
      // Call detail program
      callp('WND': SEQ1: RSFL.MSGID);
    endif;
  endif;
end-proc;