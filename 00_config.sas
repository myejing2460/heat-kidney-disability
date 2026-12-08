/* Purpose: library paths and study settings used by 01 and 02 */

%let path_nhis = /path/to/nhis/user_data;
%let path_work = /path/to/project/work;
%let path_out  = /path/to/project/output;

libname nhis "&path_nhis";
libname wrk  "&path_work";

%let year_start  = 2015;
%let year_end    = 2024;
%let month_start = 6;
%let month_end   = 9;
