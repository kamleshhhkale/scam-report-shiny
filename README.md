# Scam Report Dashboard — Interactive R Shiny Data Visualisation

An interactive, web-hosted data visualisation dashboard built with R and Shiny. The dashboard explores scam report patterns across six Australian states using real-world 2024 data from the ACCC Scamwatch portal — covering financial losses, scam types, contact methods, age groups, and gender demographics.

🔗 **Live App:** https://kamleshhhkale.shinyapps.io/project/

---

## 📌 Table of Contents

- [Project Overview](#-project-overview)
- [Repository Structure](#-repository-structure)
- [Demo](#-demo)
- [Key Features](#️-key-features)
- [Tech Stack](#️-tech-stack)
- [How to Run Locally](#️-how-to-run-locally)
- [How to Deploy Live](#-how-to-deploy-live-shinyappsio)
- [Dataset](#-dataset)
- [Author](#-author)

---

## 🔍 Project Overview

This interactive dashboard project demonstrates my ability to build end-to-end data storytelling solutions using R and Shiny. The dashboard helps users explore scam patterns across Australian states, using real-world open data from the ACCC Scamwatch portal.

I manually collected scam reports from six Australian states — NSW, VIC, QLD, SA, WA, and TAS — for the year 2024. Each dataset was inspected for consistency and then merged into a unified dataset with **45,306 rows and 9 columns**. Minor cleaning was applied — monetary values were converted to numeric, and categorical fields were converted into factors to support dropdown filtering in the Shiny UI.

This project highlights my ability to transform raw public data into a clean, interactive, and insightful product that serves both public awareness and data communication purposes.

---

## 📁 Repository Structure

```
scam-report-shiny/
│
├── app.R                        ← Main Shiny app (UI + server logic)
├── README.md                    ← You are here
├── shinyapps.txt                ← Live deployment link
│
├── data/
│   ├── scam-reports.csv         ← Merged dataset used by the app (45,306 rows)
│   ├── scam-reports.xlsx        ← Author-merged file for data exploration
│   └── states/                  ← Raw per-state source files (Scamwatch)
│       ├── NSW.csv
│       ├── QLD.csv
│       ├── SA.csv
│       ├── TAS.csv
│       ├── VIC.csv
│       └── WA.csv
│
└── screenshots/                 ← Dashboard tab screenshots
    ├── Tab-1.jpeg
    ├── Tab-1.1.jpeg
    ├── Tab-2.jpeg
    ├── Tab-3.jpeg
    └── Tab-4.jpeg
```

---

## 🚀 Demo

The following screenshots show the Scam Report Dashboard running live.

### Tab 1 — State Overview
![State Overview](screenshots/Tab-1.jpeg)
![State Overview Filtered](screenshots/Tab-1.1.jpeg)

### Tab 2 — Scam Heatmap
![Scam Heatmap](screenshots/Tab-2.jpeg)

### Tab 3 — Cost vs Reach
![Cost vs Reach](screenshots/Tab-3.jpeg)

### Tab 4 — References
![References](screenshots/Tab-4.jpeg)

---

## ⚙️ Key Features

- **Tab 1 – State Overview** — Visual filters for state, scam type, age group, and gender. Four KPI value boxes show total reported losses, scam count, top scam type by financial loss, and most common contact method. A bar chart summarises scam reports by state.

- **Tab 2 – Scam Heatmap** — A heatmap showing which scam types target different age groups, filterable by state and gender. Highlights vulnerable demographics at a glance.

- **Tab 3 – Cost vs Reach (Bubble Plot)** — Select a state to view the top 10 scam types by total financial loss. Bubble size reflects total loss, x-axis shows average loss per report, and y-axis shows number of reports — visualising the trade-off between reach and impact.

- **Tab 4 – References** — Documents the data source, merging process, and APA 7th edition citation.

---

## 🛠️ Tech Stack

| Category | Tools |
|---|---|
| Language | R |
| Dashboard Framework | Shiny, shinydashboard |
| Data Wrangling | tidyverse (dplyr, tidyr, readr, stringr) |
| Visualisation | ggplot2, plotly |
| Formatting | scales |
| Deployment | shinyapps.io (Posit) |

---

## ⚙️ How to Run Locally

**1. Clone the repository**
```bash
git clone https://github.com/kamleshhhkale/scam-report-shiny.git
cd scam-report-shiny
```

**2. Open in RStudio**

Open `app.R` in RStudio.

**3. Install required packages**

Run this once in your R console if you haven't already:
```r
install.packages(c("shiny", "shinydashboard", "tidyverse", "plotly", "scales"))
```

**4. Run the app**

Click the **Run App** button in RStudio, or run this in the console:
```r
shiny::runApp()
```

The dashboard will open in your browser or in RStudio's viewer pane.

> **Note:** Make sure your working directory is the root of the project (where `app.R` lives) so that the data path `data/scam-reports.csv` resolves correctly.

---

## 🌐 How to Deploy Live (shinyapps.io)

This is how to publish your own version of the app to the web using [shinyapps.io](https://www.shinyapps.io/).

**1. Install the `rsconnect` package**
```r
install.packages("rsconnect")
```

**2. Create a free account at [shinyapps.io](https://www.shinyapps.io/)**

**3. Get your token from shinyapps.io**

- Log in at [shinyapps.io](https://www.shinyapps.io/)
- Click your name (top right) → **Tokens**
- Click **Add Token** → then **Show** → then **Show Secret** → then **Copy to Clipboard**

You'll copy a command that looks like this:
```r
rsconnect::setAccountInfo(
  name   = 'your-username',
  token  = 'YOUR_TOKEN_HERE',
  secret = 'YOUR_SECRET_HERE'
)
```

> **Never share your token/secret publicly.** Do not paste this into any file you commit to GitHub.

**4. Connect your shinyapps.io account in RStudio**

- Open `app.R` in RStudio
- Click the **Publish** button (blue icon) in the top-right corner of the editor
- A dialog appears — select **ShinyApps.io**
- On the next screen, paste the token command you copied into the text box
- Click **Connect Account**

**5. Select files and publish**

After connecting, RStudio will show you a list of files to include. Make sure at minimum these are ticked:

- ✅ `app.R` — required, this is the app itself
- ✅ `data/` — required, the app reads from this folder

Everything else (screenshots, README, shinyapps.txt) is optional and won't affect the app running.

- Confirm the **Title** matches what you want your app URL to be (e.g. `scam-report-shiny`)
- Click **Publish**

RStudio will package and upload your app. Once done, your live URL will be:
```
https://your-username.shinyapps.io/scam-report-shiny/
```

---

## 📂 Dataset

The data was sourced from the **Scamwatch** portal managed by the Australian Competition and Consumer Commission (ACCC).

- 2024 scam reports manually downloaded across 6 states: NSW, QLD, SA, TAS, VIC, WA
- Merged into a single dataset: **45,306 rows × 9 columns**
- Key columns: `Address_State`, `Category_Level_3` (scam type), `Complainant_Age`, `Complainant_Gender`, `Scam___Contact_Mode`, `Amount_lost`, `Number_of_reports`

**Reference (APA 7th Ed):**
Australian Competition and Consumer Commission. (2019, July 4). *Scamwatch*. https://www.scamwatch.gov.au

---

## 👤 Author

**Kamlesh Appasaheb Kale** <br>
RMIT University - MATH2270 Data Visualisation and Communication