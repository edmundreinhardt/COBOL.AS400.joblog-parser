  /* @                                                               */
  /* devsoftprog.AS400.joblog-parser                                 */
  /* Copyright (c) 2011,2012,2013,2026 tigo                          */
  /* MIT License (MIT)                                               */
  /* @                                                               */
  /* THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR */
  /* IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, */
  /* FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE */
  /* AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER */
  /* LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, */
  /* OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN */
  /* THE SOFTWARE.                                                   */
  /* @                                                               */
  /*         change log:                                             */
  /*                                                                 */
  /*                 Apr2011 - Initial version                       */
  /*                 Mar2026 - Added F4 prompt support               */
  /*                                                                 */
  /* @                                                               */
  /*                                                                 */
  /* Purpose: Display WRKSPLF to allow user to select a job         */
  /*          This provides F4 prompt functionality for job selection */
  /*                                                                 */
             PGM        PARM(&JOBNAME &JOBNBR)
             DCL        VAR(&JOBNAME)   TYPE(*CHAR) LEN(10)
             DCL        VAR(&JOBNBR)    TYPE(*CHAR) LEN(10)
             
             /* If job name is provided, show spooled files for that job */
             IF         COND(&JOBNAME *NE '          ') THEN(DO)
                IF         COND(&JOBNBR *NE '          ') THEN(DO)
                   /* Show spooled files for specific job */
                   WRKSPLF    JOB(&JOBNBR/*N/&JOBNAME)
                   MONMSG     MSGID(CPF0000)
                ENDDO
                ELSE       CMD(DO)
                   /* Show all spooled files for job name */
                   WRKSPLF    SELECT(&JOBNAME)
                   MONMSG     MSGID(CPF0000)
                ENDDO
             ENDDO
             ELSE       CMD(DO)
                /* Show all spooled files for current user */
                WRKSPLF
                MONMSG     MSGID(CPF0000)
             ENDDO
             
             RETURN
             ENDPGM