# ==============================================================================
# Scam Report Shiny
# Author: Kamlesh Kale
# Data Source: Scamwatch (ACCC) - 2024 Scam Reports across 6 Australian States
# Description: An interactive R Shiny dashboard to explore scam report patterns
#              across NSW, QLD, SA, TAS, VIC, and WA — visualising report volume,
#              financial loss, scam types, age groups, and contact methods.
# Live App: https://kamleshhhkale.shinyapps.io/project/
# ==============================================================================


# ------------------------------------------------------------------------------
# SECTION 1: CLEAR WORKSPACE & LOAD LIBRARIES
# ------------------------------------------------------------------------------

rm(list = ls())

library(shiny)
library(shinydashboard)
library(tidyverse)
library(plotly)
library(scales)


# ------------------------------------------------------------------------------
# SECTION 2: IMPORT & CLEAN DATA
# ------------------------------------------------------------------------------

# Read the merged scam report dataset (45,306 rows x 9 columns)
# This CSV is a union of state-level files downloaded from Scamwatch
scam_data <- read_csv("data/scam-reports.csv")

# Preview structure
head(scam_data)
print(summary(scam_data))
str(scam_data)

# Check for missing values
# Note: we intentionally retain rows with missing Amount_lost
# so all scam reports are counted, even those without a dollar figure
colSums(is.na(scam_data))

# Clean Amount_lost: strip "$" and "," symbols, convert to numeric
scam_data$Amount_lost <- scam_data$Amount_lost %>%
  str_replace_all("\\$", "") %>%
  str_replace_all(",", "") %>%
  as.numeric()

# Encode categorical columns as factors for clean dropdown filters
scam_data$Category_Level_3   <- factor(scam_data$Category_Level_3)
scam_data$Address_State       <- factor(scam_data$Address_State)
scam_data$Complainant_Age     <- factor(scam_data$Complainant_Age, ordered = TRUE)
scam_data$Scam___Contact_Mode <- factor(scam_data$Scam___Contact_Mode)
scam_data$Complainant_Gender  <- factor(scam_data$Complainant_Gender)

# Confirm column types after encoding
sapply(scam_data, class)


# ------------------------------------------------------------------------------
# SECTION 3: UI LAYOUT
# ------------------------------------------------------------------------------

ui <- dashboardPage(

  dashboardHeader(title = "Scam Report"),

  dashboardSidebar(
    sidebarMenu(
      menuItem("State Overview", tabName = "tab1", icon = icon("chart-column")),
      menuItem("Scam Heatmap",   tabName = "tab2", icon = icon("th")),
      menuItem("Cost vs Reach",  tabName = "tab3", icon = icon("circle")),
      menuItem("References",     tabName = "tab4", icon = icon("book-open"))
    )
  ),

  dashboardBody(
    tabItems(

      # --------------------------------------------------------------------
      # TAB 1: State Overview
      # Bar chart of scam report counts by state, with 4 KPI value boxes
      # Filters: State, Scam Type, Age Group, Gender
      # --------------------------------------------------------------------
      tabItem(tabName = "tab1",
        fluidRow(
          column(3, selectInput("stateInput",   "Select State",
                                choices = c("All", levels(scam_data$Address_State)))),
          column(3, selectInput("scamTypeInput","Select Scam Type",
                                choices = c("All", levels(scam_data$Category_Level_3)))),
          column(3, selectInput("ageInput",     "Select Age Group",
                                choices = c("All", levels(scam_data$Complainant_Age)))),
          column(3, selectInput("genderInput",  "Select Gender",
                                choices = c("All", levels(scam_data$Complainant_Gender))))
        ),
        fluidRow(
          valueBoxOutput("box_loss",        width = 3),
          valueBoxOutput("box_reports",     width = 3),
          valueBoxOutput("box_top_scam",    width = 3),
          valueBoxOutput("box_top_contact", width = 3)
        ),
        br(),
        plotlyOutput("barPlotState")
      ),

      # --------------------------------------------------------------------
      # TAB 2: Scam Heatmap
      # Heatmap of scam types vs age groups, coloured by report count
      # Filters: State, Gender
      # --------------------------------------------------------------------
      tabItem(tabName = "tab2",
        fluidRow(
          column(6, selectInput("heat_state",  "Select State",
                                choices = levels(scam_data$Address_State))),
          column(6, selectInput("heat_gender", "Select Gender",
                                choices = levels(scam_data$Complainant_Gender)))
        ),
        br(),
        plotlyOutput("heatmapPlot")
      ),

      # --------------------------------------------------------------------
      # TAB 3: Cost vs Reach (Bubble Chart)
      # Top 10 scam types by total financial loss for a selected state
      # X = avg loss per report, Y = number of reports, bubble size = total loss
      # Filters: State
      # --------------------------------------------------------------------
      tabItem(tabName = "tab3",
        fluidRow(
          column(12, selectInput("bubble_state", "Select State",
                                 choices  = levels(scam_data$Address_State),
                                 selected = "South Australia"))
        ),
        br(),
        h3("Top 10 Scam Types by Financial Loss", align = "center"),
        p("This bubble chart displays the top 10 scam types in the selected state
          based on total financial losses. The x-axis represents average loss per report,
          the y-axis shows number of reports, and the bubble size reflects total loss."),
        br(),
        plotlyOutput("bubblePlot")
      ),

      # --------------------------------------------------------------------
      # TAB 4: References
      # Data source documentation and APA citation
      # --------------------------------------------------------------------
      tabItem(tabName = "tab4",
        br(),
        h3("Data Source and Reference"),
        p("The data used in this dashboard was sourced from the Scamwatch website
          managed by the Australian Competition and Consumer Commission (ACCC).
          Specifically, scam reports from the year 2024 were manually downloaded
          across six states: New South Wales (NSW), Queensland (QLD), South Australia (SA),
          Tasmania (TAS), Victoria (VIC), and Western Australia (WA)."),
        p("Each file was then inspected for structure and consistency, and merged into
          a single dataset with 45,306 rows and 9 columns, retaining consistent column
          names from the first state file. Minimal cleaning was applied to convert monetary
          values to numeric and encode categorical dropdown filters (e.g., Age, Gender,
          Scam Type, Contact Method). The unified dataset enabled a streamlined, interactive
          analysis via Shiny."),
        br(),
        h4("Reference (APA 7th Ed):"),
        p("Australian Competition and Consumer Commission. (2019, July 4). Scamwatch.
          https://www.scamwatch.gov.au")
      )

    )
  )
)


# ------------------------------------------------------------------------------
# SECTION 4: SERVER LOGIC
# ------------------------------------------------------------------------------

server <- function(input, output) {

  # --- Reactive filter: applies all Tab 1 dropdown selections ---------------
  filtered_data <- reactive({
    data <- scam_data
    if (input$stateInput   != "All") data <- data %>% filter(Address_State    == input$stateInput)
    if (input$scamTypeInput != "All") data <- data %>% filter(Category_Level_3 == input$scamTypeInput)
    if (input$ageInput      != "All") data <- data %>% filter(Complainant_Age  == input$ageInput)
    if (input$genderInput   != "All") data <- data %>% filter(Complainant_Gender == input$genderInput)
    return(data)
  })

  # --- KPI Box 1: Total reported financial losses ---------------------------
  output$box_loss <- renderValueBox({
    total <- sum(filtered_data()$Amount_lost, na.rm = TRUE)
    valueBox(
      value    = tags$h3(dollar(total), style = "font-weight: bold; font-size: 24px;"),
      subtitle = tags$p("Reported losses", style = "font-size: 13px;"),
      icon     = icon("dollar-sign"),
      color    = "red"
    )
  })

  # --- KPI Box 2: Total number of scam reports ------------------------------
  output$box_reports <- renderValueBox({
    count <- sum(filtered_data()$Number_of_reports, na.rm = TRUE)
    valueBox(
      value    = tags$h3(format(count, big.mark = ","), style = "font-weight: bold; font-size: 24px;"),
      subtitle = tags$p("Reported scams", style = "font-size: 13px;"),
      icon     = icon("triangle-exclamation"),
      color    = "blue"
    )
  })

  # --- KPI Box 3: Top scam type by total financial loss ---------------------
  output$box_top_scam <- renderValueBox({
    top_scam <- filtered_data() %>%
      group_by(Category_Level_3) %>%
      summarise(Total = sum(Amount_lost, na.rm = TRUE)) %>%
      arrange(desc(Total)) %>%
      slice(1)

    valueBox(
      value    = tags$h3(paste(top_scam$Category_Level_3), style = "font-weight: bold; font-size: 20px;"),
      subtitle = tags$p(paste("Top scam by loss:", dollar(top_scam$Total)), style = "font-size: 13px;"),
      icon     = icon("building-columns"),
      color    = "orange"
    )
  })

  # --- KPI Box 4: Top contact method by report volume -----------------------
  output$box_top_contact <- renderValueBox({
    top_contact <- filtered_data() %>%
      group_by(Scam___Contact_Mode) %>%
      summarise(Total = sum(Number_of_reports, na.rm = TRUE)) %>%
      arrange(desc(Total)) %>%
      slice(1)

    valueBox(
      value    = tags$h3(top_contact$Scam___Contact_Mode, style = "font-weight: bold; font-size: 20px;"),
      subtitle = tags$p(paste("Most reports:", format(top_contact$Total, big.mark = ",")), style = "font-size: 13px;"),
      icon     = icon("envelope"),
      color    = "green"
    )
  })

  # --- Tab 1 Chart: Bar chart — reports by state ----------------------------
  output$barPlotState <- renderPlotly({
    bar_data <- filtered_data() %>%
      group_by(Address_State) %>%
      summarise(Total = sum(Number_of_reports, na.rm = TRUE))

    gg <- ggplot(bar_data,
                 aes(x = Address_State, y = Total, fill = Address_State,
                     text = paste0("State: ", Address_State, "<br>Reports: ", Total))) +
      geom_col(width = 0.6, show.legend = FALSE) +
      labs(title = "Scam Reports by State", x = "State", y = "Number of Reports") +
      scale_fill_brewer(palette = "Set3") +
      theme_minimal(base_size = 15) +
      theme(plot.title = element_text(face = "bold", hjust = 0.5))

    ggplotly(gg, tooltip = "text")
  })

  # --- Tab 2 Reactive: filter heatmap data by state + gender ----------------
  heatmap_data <- reactive({
    scam_data %>%
      filter(Address_State == input$heat_state,
             Complainant_Gender == input$heat_gender) %>%
      group_by(Category_Level_3, Complainant_Age) %>%
      summarise(Reports = sum(Number_of_reports, na.rm = TRUE)) %>%
      ungroup()
  })

  # --- Tab 2 Chart: Heatmap — scam type vs age group ------------------------
  output$heatmapPlot <- renderPlotly({
    plot_data <- heatmap_data() %>%
      mutate(label = paste0("Age Group: ", Complainant_Age,
                            "<br>Scam Type: ", Category_Level_3,
                            "<br>Reports: ", Reports))

    gg <- ggplot(plot_data,
                 aes(x = Complainant_Age, y = fct_rev(Category_Level_3),
                     fill = Reports, text = label)) +
      geom_tile(color = "white", width = 0.9, height = 0.9) +
      scale_fill_gradientn(
        colours  = c("#fee5d9", "#fcae91", "#fb6a4a", "#de2d26", "#a50f15"),
        name     = "Reports",
        na.value = "grey90"
      ) +
      labs(
        title = "Scam Targeting Patterns by Age Group and Scam Type",
        x     = "Age Group",
        y     = "Scam Type"
      ) +
      theme_minimal(base_size = 11) +
      theme(
        plot.title  = element_text(face = "bold", size = 14, hjust = 0.5, margin = margin(b = 10)),
        axis.text.y = element_text(size = 8),
        axis.text.x = element_text(size = 9),
        axis.title  = element_text(size = 10),
        legend.title = element_text(size = 10),
        legend.text  = element_text(size = 8),
        panel.grid   = element_blank()
      )

    ggplotly(gg, tooltip = "text")
  })

  # --- Tab 3 Chart: Bubble chart — cost vs reach for top 10 scam types -----
  output$bubblePlot <- renderPlotly({
    bubble_data <- scam_data %>%
      filter(Address_State == input$bubble_state,
             !is.na(Amount_lost),
             !is.na(Number_of_reports)) %>%
      group_by(Category_Level_3) %>%
      summarise(
        TotalLoss    = sum(Amount_lost, na.rm = TRUE),
        TotalReports = sum(Number_of_reports, na.rm = TRUE)
      ) %>%
      mutate(AvgLoss = TotalLoss / TotalReports) %>%
      arrange(desc(TotalLoss)) %>%
      slice(1:10)

    p <- ggplot(bubble_data,
                aes(x = AvgLoss, y = TotalReports,
                    size = TotalLoss, color = Category_Level_3,
                    text = paste0("Scam Type: ", Category_Level_3,
                                  "<br>Reports: ", TotalReports,
                                  "<br>Total Loss: ", dollar(TotalLoss),
                                  "<br>Avg Loss: ", dollar(AvgLoss)))) +
      geom_point(alpha = 0.75) +
      scale_size_continuous(range = c(10, 30), guide = "none") +
      scale_x_continuous(limits = c(3000, 30000), labels = dollar) +
      labs(
        x     = "Average Loss per Report ($)",
        y     = "Number of Reports",
        color = "Scam Type"
      ) +
      theme_minimal(base_size = 12) +
      theme(plot.title = element_text(face = "bold", hjust = 0.5))

    ggplotly(p, tooltip = "text")
  })

}


# ------------------------------------------------------------------------------
# SECTION 5: RUN APP
# ------------------------------------------------------------------------------

shinyApp(ui, server)

