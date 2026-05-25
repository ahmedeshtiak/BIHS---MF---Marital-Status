/************************************************************************************************
Project:		BIHS 
Organization:	BIGD, BracU
Author:			Ahmed Eshtiak
Date created:	18/02/2026
Last edited:	20/03/2026
Last edited by: Ahmed Eshtiak
Description:	Analyzing Monotonicity Between Marital Status and Microfinance Enrollment 
	
***************************************************************************************************/

********************
**# Necessary Setup

clear all                     
clear matrix                
set more off                  
version 17                   
cap log close _all          
cap estimates drop _all   
set maxvar 50000

**# Set File Path
global BIHS "C:\Users\User\Dropbox\BIHS"

**# Set global paths
global RAW "${BIHS}\0_raw"
global CLEAN "${BIHS}\1_clean"
global DO "${BIHS}\3_do"
global RESULT "${BIHS}\4_result"
global GRAPH "${BIHS}\5_graph"

**# Set sub-global paths
global R18 "$RAW\BIHS 2018-19"
global R15 "$RAW\BIHS 2015"
global R11 "$RAW\BIHS 2011-2012"

**# Set sub-global paths
global C18 "$CLEAN\BIHS 2018-19"
global C15 "$CLEAN\BIHS 2015"
global C11 "$CLEAN\BIHS 2011-2012"


***************************
**# BIHS 2015
***************************
**# Demographic Module
use "$R15/002_r2_mod_a_female", clear

drop if flag_fem_a != 1
drop  hh_type
rename dcode  district_code
rename District_Name district_name
rename uzcode upazila_code
rename Upazila_Name upazila_name
rename uncode union_code
rename Union_Name union_name
destring Village, gen (village_code)

drop district_name district_code upazila_name union_name flag_fem_a upazila_code union_code
drop District Upazila Union
drop mouzacode 
gen year = 2015
sort a01
save "$C15/demo15", replace

**# Master Module
use "$R15/078_r2_mod_z1_female", clear
drop if !missing(flag_z1)
drop hh_type flag_z1
sort a01 z_1
save "$C15/master_z1", replace

use "$C15/demo15", clear
merge m:1 a01 using "$C15/master_z1"
keep if _merge == 3
drop _merge
save "$C15/bihs_15", replace

**# Women's Autonomy
use "$R15/079_r2_mod_z2_female", clear
drop if !missing(flag_z2)
sort a01 
keep z2_05_1 z2_05_2 a01
save "$C15/master_z2", replace


use "$C15/bihs_15", clear
merge m:1 a01 using "$C15/master_z2"
drop _merge
save "$C15/bihs_15", replace


**# Individual Information

use "$R15\003_r2_male_mod_b1", clear
drop if flag_m_a == 2
drop if flag_m_a == 4
rename mid z_1
rename b1_01 sex_b1
rename b1_02 age_b1
drop date order flag_m_a FTF_vill mem_stat b1_04 b1_05 b1_06
tempfile b1
save `b1'
use "$C15\bihs_15", clear
merge 1:1 a01 z_1 using `b1'
tab _merge
drop if _merge == 2
drop _merge

save "$C15/bihs_15", replace


**# Survey Weight

use "$R15/BIHS FTF 2015 survey sampling weights", clear
keep a01 hhweight popweight
save "$C15/weights15", replace

use "$C15/bihs_15", clear
merge m:1 a01 using "$C15/weights15"
drop if _merge == 2
drop _merge
save "$C15/bihs_15", replace


**# Household Label Lone

use "$R15\013_r2_mod_f_male", clear
rename mid z_1
duplicates report a01 z_1
count if missing(z_1)
drop if z_1 == .
duplicates report a01 z_1
drop hh_type
tempfile loan
save `loan'

use "$C15\bihs_15", clear
merge 1:m a01 z_1 using `loan'
fre _merge
keep if _merge == 3
drop _merge

preserve
    keep if missing(f03)
    drop f01 f02 f02_a f02_b f02_c f03 f04 f05 f06_a f06_b f06_c f07 f08 f09 f10 f11 f12
    tempfile no_loans
    save `no_loans'
restore
keep if !missing(f03)
drop f01 f02 f02_a f02_b f02_c
reshape wide f04 f05 f06_a f06_b f06_c f07 f08 f09 f10 f11 f12, i(a01 z_1) j(f03)
append using `no_loans'

* Label loan variables 
forvalues i = 1/9 {
    capture label var f04`i'   "Loan `i': Source of loan"
    capture label var f05`i'   "Loan `i': NGO name (if source is NGO)"
    capture label var f06_a`i' "Loan `i': Main use of loan (1st)"
    capture label var f06_b`i' "Loan `i': Main use of loan (2nd)"
    capture label var f06_c`i' "Loan `i': Main use of loan (3rd)"
    capture label var f07`i'   "Loan `i': Amount of loan"
    capture label var f08`i'   "Loan `i': Interest rate"
    capture label var f09`i'   "Loan `i': Outstanding amount"
    capture label var f10`i'   "Loan `i': Outstanding with/without interest"
    capture label var f11`i'   "Loan `i': Max borrowable from this source"
    capture label var f12`i'   "Loan `i': Amount applied for"
}

save "$C15/bihs_15", replace

********************
**# BIHS 2018
*******************

**# Demographic Module
use "$R18/092_bihs_r3_female_mod_a", clear
drop if consent_a == .

drop hh_type stime_h_a stime_m_a res_id_a consent_a x1 a16_* a18 a19 a20_* a21 a22 a23 a24 a25 a26 a27oth etime_h_a etime_m_a hhid2 a13oth a14oth a15oth community_id a27

rename district   district_code
rename upazila    upazila_code
rename union      union_code
rename mouza      mouza_code
rename village    village_code
drop mouza_code 
drop round
gen year = 2018
sort a01
drop district_code upazila_code union_code
save "$C18/demo18", replace


**# Master Module 18
use "$R18/121_bihs_r3_female_mod_z1", clear

drop stime_h_z12 stime_m_z12 res_id_z12 consent_z12 hh_type hhid2 round flag z1_02oth z1_03oth z1_06oth z1_08oth z1_09oth z1_11oth z1_13oth z1_14oth z1_15aoth z1_15both z1_15coth z1_15doth z1_15eoth
sort a01 z_1
save "$C18/master_z1", replace


use "$C18/demo18", clear
merge m:1 a01 using "$C18/master_z1"
keep if _merge == 3
drop _merge
save "$C18/bihs_18", replace

**# Women's Autonomy 
use "$R18/122_bihs_r3_female_mod_z2", clear
drop if !missing(flag)
sort a01 
keep z2_05_1 z2_05_2 a01
save "$C18/master_z2", replace

use "$C18/bihs_18", clear
merge m:1 a01 using "$C18/master_z2"
drop _merge

save "$C18/bihs_18", replace


**# Individual Information

use "$R18\010_bihs_r3_male_mod_b1", clear
keep if consent_b ==1
rename mid z_1
rename b1_01 sex_b1
rename b1_02 age_b1

drop stime_h_b stime_m_b res_id_b consent_b etime_h_b etime_m_b hhid2 hh_type round flag_b1

drop b1_06oth b1_08oth b1_16oth b1_13aoth b1_13both

drop b1_15a b1_15b b1_15c b1_16 

drop b1_14 mem_stat b1_04 b1_05 b1_06

drop b1_10 b1_11 b1_12 b1_13a b1_13b
rename b1_10_r3  b1_10
rename b1_11_r3  b1_11
rename b1_12_r3  b1_12
rename b1_13a_r3 b1_13a
rename b1_13b_r3 b1_13b

recode b1_12 (2=3) (3=2)

tempfile b1
save `b1'
use "$C18\bihs_18", clear
merge 1:1 a01 z_1 using `b1'
fre _merge
drop if _merge == 2 
drop _merge
save "$C18/bihs_18", replace


**# Survey Weight
use "$R18/158_BIHS sampling weights_r3", clear
keep a01 hhweight popweight
save "$C18/weights18", replace

use "$C18/bihs_18", clear
merge m:1 a01 using "$C18/weights18"
drop if _merge == 2
drop _merge
save "$C18/bihs_18", replace

**# HH Level Loan 18
use "$R18\018_bihs_r3_male_mod_f", clear
drop stime_h_f stime_m_f res_id_f consent_f etime_h_f etime_m_f hhid2 hh_type round f02both f02coth f04oth f05oth f06aoth f06both f06coth
rename mid_f z_1

duplicates report a01 z_1
count if missing(z_1)
drop if z_1 == .
duplicates report a01 z_1

tempfile loan
save `loan'

use "$C18\bihs_18", clear
merge 1:m a01 z_1 using `loan'
fre _merge
keep if _merge == 3
drop _merge

preserve
    keep if missing(f03)
    drop f01 f02 f02_a f02_b f02_c f03 f04 f05 f06_a f06_b f06_c f07 f08 f09 f10 f11 f12
    tempfile no_loans
    save `no_loans'
restore

keep if !missing(f03)
drop f01 f02 f02_a f02_b f02_c
reshape wide f04 f05 f06_a f06_b f06_c f07 f08 f09 f10 f11 f12, i(a01 z_1) j(f03)
append using `no_loans'

* Label loan variables
forvalues i = 1/8 {
    capture label var f04`i'   "Loan `i': Source of loan"
    capture label var f05`i'   "Loan `i': NGO name (if source is NGO)"
    capture label var f06_a`i' "Loan `i': Main use of loan (1st)"
    capture label var f06_b`i' "Loan `i': Main use of loan (2nd)"
    capture label var f06_c`i' "Loan `i': Main use of loan (3rd)"
    capture label var f07`i'   "Loan `i': Amount of loan"
    capture label var f08`i'   "Loan `i': Interest rate"
    capture label var f09`i'   "Loan `i': Outstanding amount"
    capture label var f10`i'   "Loan `i': Outstanding with/without interest"
    capture label var f11`i'   "Loan `i': Max borrowable from this source"
    capture label var f12`i'   "Loan `i': Amount applied for"
}

save "$C18/bihs_18", replace

**# Further Cleaning
use "$C15/bihs_15", clear
append using "$C18/bihs_18"

save "$CLEAN/bihs_pannel", replace

order a01 z_1 year  dvcode div div_name  a10 a11 a12 a13 a14 a15  sex_b1 age_b1 b1_03 b1_04a b1_04b  b1_07 b1_08 b1_08a b1_09 b1_10 b1_11 b1_12 b1_13a b1_13b z_2 z1_01 z1_02 z1_03 z1_04  z1_05 z1_06 z1_07 z1_08 z1_09 z1_10 z1_11 z1_12 z1_13 z1_14 z1_15a z1_15b z1_15c z1_15d z1_15e z1_16a z1_16b z1_16c z1_16d z2_05_1 z2_05_2        
save "$CLEAN//bihs_pannel", replace

drop a02
forvalues i = 1/9 {
    capture replace f08`i' = . if f08`i' == 999
}	
  
**NGO Current and Ever Loan
gen ngo_current = 0
forvalues i = 1/9 {
    capture replace ngo_current = 1 if f04`i' == 6
}
label var ngo_current "Currently has NGO microfinance Loan"


gen ngo_loan_ever = (z1_12 == 1) if !missing(z1_12)

**Marital Status
gen marital_status = .
replace marital_status = 1 if z_2 == 3                   
replace marital_status = 2 if z_2 == 2                   
replace marital_status = 3 if inlist(z_2, 1, 4, 5, 6)    
label define marital_status 1 "Married (NOT living with husband)"   ///
                            2 "Married (living with husband)"       ///
                            3 "Other (widow/divorced/separated)", replace
label values marital_status marital_status
label var marital_status "Marital status of eldest woman"
tab marital, m


** Literacy and Education
gen litercy = (b1_07 == 4) if !missing(b1_07)
la de litercy 0 "Can't" 1 "Can read and write"
label values litercy litercy
label var litercy "Can read and write"

gen has_education = (b1_08 != 99 & !missing(b1_08))
la de has_education 0 "Never attended school" 1 "Ever attended school"
label var has_education "Ever attended school"

**Religion
gen religion = (a13 == 1) if !missing(a13)
la de religion 0 "Others" 1 "Muslim"
label values religion religion
label var religion "religion"

** Age 
gen age_sq = age_b1 * age_b1
label var age_sq "Age squared"

** HH Head
gen female_head = (b1_03 == 1) if !missing(b1_03)
label var female_head "Woman is household head"
label define female_head 0 "Not household head" 1 "Household head"
label values female_head female_head

** Housewife
gen housewife = (b1_10 == 82) if !missing(b1_10)
label var housewife "Occupation: housewife"
label define housewife 0 "Other occupation" 1 "Housewife"
label values housewife housewife

** Works for cash
gen works_for_cash = (z1_01 == 1) if !missing(z1_01)
label var works_for_cash "Works to earn cash"
label define works_for_cash 0 "Does not work for cash" 1 "Works to earn cash"
label values works_for_cash works_for_cash

** Mobility / autonomy for NGO
gen can_access_ngo = inlist(z2_05_1, 1, 3) if !missing(z2_05_1)
label var can_access_ngo "Can decide to go to NGO training (self or joint)"
label define can_access_ngo 0 "Cannot decide to go" 1 "Can decide (self or joint)"
label values can_access_ngo can_access_ngo

** division 
encode div_name, gen(division)

* label variables
label var marital_status "Marital status"
label define ms_short 2 "Married (living with husband)" 1 "Married (not living with husband)" 3 "Other (widow/divorced/separated)", replace
label values marital_status ms_short

label define lit_short 0 "Illiterate" 1 "Literate", replace
label values litercy lit_short

label define edu_short 0 "No formal education" 1 "Has formal education", replace
label values has_education edu_short

label define rel_short 0 "Non-Muslim" 1 "Muslim", replace
label values religion rel_short


**# Balance Pannel
egen panelid = group(a01 z_1)
bysort panelid: gen nobs = _N
tab nobs
keep if nobs == 2
drop nobs
xtset panelid year

** Summary Statistics
tabstat ngo_current ngo_loan_ever marital_status litercy has_education religion, by(year) stat(mean sd n) col(stat)


drop if z_2 == .
**# Change of Marital Status over survey round
preserve
    keep if year == 2015
    rename z_2 z2_2015
    keep panelid z2_2015
    tempfile t15
    save `t15'
restore
preserve
    keep if year == 2018
    rename z_2 z2_2018
    keep panelid z2_2018
    tempfile t18
    save `t18'
restore
preserve
    use `t15', clear
    merge 1:1 panelid using `t18', nogen
    tab z2_2015 z2_2018
restore


bysort panelid: egen ms_sd = sd(marital_status)
gen status_changed = (ms_sd > 0) if !missing(ms_sd)
tab status_changed
drop ms_sd status_changed


**#Weight
bysort panelid: egen pw_avg = mean(hhweight)

**# FE Model

**# Currently Have Loan
xtreg ngo_current i.marital_status [pw=pw_avg], fe
xtreg ngo_current i.marital_status i.litercy i.has_education i.religion [pw=pw_avg], fe

**#Ever Had Loan
xtreg ngo_loan_ever i.marital_status [pw=pw_avg], fe
xtreg ngo_loan_ever i.marital_status i.litercy i.has_education i.religion [pw=pw_avg], fe

save "$CLEAN//bihs_pannel", replace


**# Export Regression to Excel
xtreg ngo_current i.marital_status [pw=pw_avg], fe
outreg2 using "$RESULT/Table_FE_Results.xls", replace dec(3) label symbol(***, **, *) ///
    title("Table: Effect of Marital Status on NGO Microfinance Enrollment (Fixed Effects)") ///
    ctitle("Current Loan (1)") keep(2.marital_status 3.marital_status) ///
    sortvar(2.marital_status 3.marital_status) ///
    addtext("Ref: Marital status", "Married (not living with husband)", ///
	"Controls", "No", "Individual FE", "Yes", "Survey weights", "Yes") ///
    addstat("R-sq (within)", e(r2_w), "N individuals", e(N_g)) nor2

xtreg ngo_current i.marital_status i.litercy i.has_education i.religion [pw=pw_avg], fe
outreg2 using "$RESULT/Table_FE_Results.xls", append dec(3) label symbol(***, **, *) ///
    ctitle("Current Loan (2)") keep(2.marital_status 3.marital_status ///
         1.litercy 1.has_education 1.religion) ///
		 sortvar(2.marital_status 3.marital_status 1.litercy 1.has_education 1.religion) ///
    addtext("Ref: Marital status", "Married (not living with husband)", ///
            "Ref: Literacy", "Illiterate",  ///
            "Ref: Education", "No formal education", "Ref: Religion", "Non-Muslim", ///
            "Controls", "Yes",  "Individual FE", "Yes", "Survey weights", "Yes") ///
    addstat("R-sq (within)", e(r2_w), "N individuals", e(N_g)) nor2

xtreg ngo_loan_ever i.marital_status [pw=pw_avg], fe
outreg2 using "$RESULT/Table_FE_Results.xls", append dec(3) label symbol(***, **, *) ///
    ctitle("Ever Enrolled (1)") keep(2.marital_status 3.marital_status) ///
    sortvar(2.marital_status 3.marital_status) ///
    addtext("Ref: Marital status", "Married (not living with husband)", ///
            "Controls", "No", "Individual FE", "Yes", "Survey weights", "Yes") ///
    addstat("R-sq (within)", e(r2_w), "N individuals", e(N_g)) nor2

xtreg ngo_loan_ever i.marital_status i.litercy i.has_education i.religion [pw=pw_avg], fe
outreg2 using "$RESULT/Table_FE_Results.xls", append dec(3) label symbol(***, **, *) ///
    ctitle("Ever Enrolled (2)") keep(2.marital_status 3.marital_status ///
         1.litercy 1.has_education 1.religion) sortvar(2.marital_status 3.marital_status ///
            1.litercy 1.has_education 1.religion) ///
    addtext("Ref: Marital status", "Married (not living with husband)", ///
            "Ref: Literacy", "Illiterate",  "Ref: Education", "No formal education", ///
            "Ref: Religion", "Non-Muslim", "Controls", "Yes", "Individual FE", "Yes", ///
            "Survey weights", "Yes") addstat("R-sq (within)", e(r2_w), "N individuals", e(N_g)) nor2
			
save "$CLEAN/bihs_pannel", replace

