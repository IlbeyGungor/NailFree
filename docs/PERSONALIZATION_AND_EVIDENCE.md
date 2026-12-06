# Personalization, activity library, and evidence

NailFree uses a deterministic profile derived on-device from stable quiz answer IDs. `ProgramProfile.fromAnswers` accepts missing answers, ignores unknown IDs, deduplicates selected triggers and responses, and preserves multiple focus areas. An empty profile starts with general observation and comfortable response practice.

## Answer mapping

| Answer signal | Focus area | Activity adaptation |
| --- | --- | --- |
| Awareness after biting or when someone mentions it, or automatic frequency | Automatic movement | Recognize hand position and first movements retrospectively. Repeat the awareness exercises in continuation phases with less reliance on logging. |
| Stress selected as a context | Stressful moments | Use a comfortable relaxation response if no response is selected. |
| Boredom selected as a context | Boredom | Suggest an easy hand activity that suits the current task. |
| Work, study, or concentration selected as a context | Concentration | Practice a contextual response that fits the activity. Work and study can anchor optional reminders. |
| Uneven edge selected as a context | Uneven nail edges | Offer gentle filing of the edge with a clean file and leave injured or painful areas alone. |
| No matching signal | Explore your patterns | Use general awareness practice. |

Selected alternatives take priority over defaults. The program rotates through known contexts and responses so these choices can be explored across activities. A seven-day challenge can sit inside the initial 30-day program or a continuation. A 90-day goal or selected 90-day continuation suggests optional photo check-ins every 14 days. The default and 60-day continuation suggest every seven days. Reminder context is advisory and never grants notification permission or schedules a notification. Optional finger tracking accepts the ten stable hand-map IDs or expands the explicit all-fingers selection. Uncertain answers leave finger tracking and numeric frequency estimates unset.

Present daily estimates as self-reported, then multiply each known endpoint by seven for a weekly estimate. Open-ended ranges retain only a lower bound. Missing, invalid, or reversed ranges have no computed weekly value. Changing a goal updates the profile without changing activity IDs or historical completion records.

## Activity content

`lib/features/program/program_content.dart` contains 30 distinct daily practices. The first seven days cover recognition, the next seven comfortable responses, the next seven routine and environment changes, and the final nine setbacks and maintenance. Days 31–60 pair the practices with transfer exercises for different contexts. Days 61–90 pair them with maintenance exercises designed for sustainable self-directed practice.

Every activity exposes a title, learning objective, short explanation, practice, optional reflection prompt, and estimated duration. The supporting explanation and reflection align with the weekly theme. Bundled content has English, German, Spanish, French, and Turkish versions. Pass the app's resolved language to `ProgramActivity.forDay` and `ProgramEvidence.context`. The library also accepts region-tagged locales and falls back to English for unsupported languages.

## Evidence registry

| Reference | Scope and app use |
| --- | --- |
| Lee and Lipner, 2022 clinical review | Cites estimated general-population prevalence of 20–30%. Estimates differ by age and study. The review also covers awareness, competing responses, and social support in habit reversal training. [Original review](https://pmc.ncbi.nlm.nih.gov/articles/PMC8953487/) |
| Yaemsiri et al., 2010 | Observed a mean fingernail growth rate of 3.47 mm/month in 22 healthy young adults. The illustrative slider uses `3.47 × days / 30.44` at 0, 7, 14, 30, 60 and 90 days. The calculation illustrates a study average. [Original abstract](https://pubmed.ncbi.nlm.nih.gov/19744178/) |
| Twohig et al., 2003 | In a small controlled adult trial, 15 participants received habit reversal training and 15 discussed nail biting as the control. The studied protocol covered awareness, competing responses and social support over three sessions. Nail length increased 22% versus 3%, respectively. Use this evidence to inform educational design and avoid promising equivalent results. [Original abstract](https://pubmed.ncbi.nlm.nih.gov/12590622/) |
| Gollwitzer and Sheeran, 2006 | Meta-analysis of 94 independent tests of implementation intentions across varied settings. Supports the use of specific if–then practice plans. [Original publication](https://doi.org/10.1016/S0065-2601(06)3938002-1) |

The educational program draws on habit-change principles. Users with significant pain, recurrent bleeding, swelling, signs of infection, substantial nail damage, or persistent distress should seek advice from a qualified healthcare professional.
