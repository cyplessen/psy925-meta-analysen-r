# Codebook for extraction.csv

One row per comparison and outcome (e.g. a study with two questionnaires has
two rows). The column names follow the Metapsy data standard:
<https://docs.metapsy.org/data-preparation/format/>

The example data are an extract from the Metapsy database "Psychotherapy vs.
control for depression" (<https://doi.org/10.5281/zenodo.7254845>): all
comparisons with problem-solving therapy for which means and SDs are available.
The full list of codes is in the Metapsy documentation.

ADAPT: Replace the example data with your own and describe every column here
precisely enough that a second person would code it the same way.

| Column | Meaning | Values |
|:--|:--|:--|
| study | First author and year | Text, e.g. "Arean, 1993" |
| year | Year of publication | Number |
| country | Region of the study | Metapsy code, e.g. us, uk, eu |
| condition_arm1 | Intervention | here always pst (problem-solving therapy) |
| condition_arm2 | Control condition | wl = waiting list, cau = care as usual, other ctr = other control |
| instrument | Outcome measure | e.g. bdi-1, phq-9, hdrs-17 |
| rating | Who measured? | self-report, clinician |
| mean_arm1, sd_arm1, n_arm1 | Mean, SD, n of the intervention at the end of treatment | Numbers |
| mean_arm2, sd_arm2, n_arm2 | Mean, SD, n of the control at the end of treatment | Numbers |
| format | Treatment format | e.g. ind = individual, grp = group, gsh = guided self-help, tel = telephone |
| target_group | Target group | Metapsy code, e.g. adul = adults, old = older adults |
| n_sessions_arm1 | Number of sessions of the intervention | Number |
| sg | Adequate sequence generation | 1 = yes, 0 = no or unclear |
| ac | Allocation concealment | 1 = yes, 0 = no or unclear |
| ba | Blinded outcome assessment | 1 = yes, 0 = no or unclear, sr = self-report |
| itt | Intention-to-treat analysis | 1 = yes, 0 = no or unclear |
| rob | Number of criteria met | 0 to 4, higher = lower risk of bias |

Note on direction: for all instruments in the example data, low scores mean
less depression.
