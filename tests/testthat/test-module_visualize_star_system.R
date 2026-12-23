#' App driver from `shinytest2` has issues with stability when running from
#' inside R CMD check - we are skipping the tests in that scenario.
#' The tests will still run correctly when `devtools::test()` is called.
if (!identical(Sys.getenv("_R_CHECK_PACKAGE_NAME_"), ""))
  skip("Skipping app tests on R CMD check.")

options(shiny.testmode = TRUE)

describe("module_visualize_star_system", {
  it("renders plot without errors", {
    test_data = data.frame(
      st_teff = c(5800, 4500, 3000),
      st_lum = c(1.0, 0.5, 0.05)
    )

    app = shinytest2::AppDriver$new(
      shiny::shinyApp(
        ui = visualize_star_system_ui("test_star"),
        server = function(input, output, session) {
          visualize_star_system_server("test_star", shiny::reactive(test_data))
        }
      )
    )

    # Wait longer for the reactive updates to complete #
    app$wait_for_idle(500)

    # Check if plot HTML is present
    plot_html = app$get_html("#test_star-system_plot")
    expect_true(plot_html != "")
  })

  it("keeps planet orbit positions fixed when toggling show_hz and show_legend", {
    system_one = data.frame(
      pl_orbsmax = c(0.05, 0.1, 0.2),
      pl_dens = c(5.5, 3.9, 1.3),
      pl_rade = c(1.0, 1.5, 3.0),
      st_teff = c(5800, 5800, 5800),
      st_lum = c(0, 0, 0)
    )
    system_two = data.frame(
      pl_orbsmax = c(0.02, 0.04),
      pl_dens = c(5.0, 4.0),
      pl_rade = c(0.9, 1.1),
      st_teff = c(3200, 3200),
      st_lum = c(-1.5, -1.5)
    )

    plot_data_rv = shiny::reactiveVal(system_one)
    show_hz_rv = shiny::reactiveVal(FALSE)
    show_legend_rv = shiny::reactiveVal(FALSE)

    captured_offsets = list()
    orig_plot = plot_star_system
    testthat::local_mocked_bindings(
      plot_star_system = function(...) {
        res = orig_plot(...)
        captured_offsets[[length(captured_offsets) + 1]] <<- res[["data"]][["orbit_offset"]]
        res
      }
    )

    shiny::testServer(
      visualize_star_system_server,
      args = list(
        plot_data = plot_data_rv,
        show_hz = show_hz_rv,
        show_legend = show_legend_rv
      ),
      {
        session$flushReact()
        output$system_plot

        show_hz_rv(TRUE)
        session$flushReact()
        output$system_plot

        show_legend_rv(TRUE)
        session$flushReact()
        output$system_plot

        show_hz_rv(FALSE)
        session$flushReact()
        output$system_plot

        plot_data_rv(system_two)
        session$flushReact()
        output$system_plot
      }
    )

    expect_length(captured_offsets, 5)
    expect_equal(captured_offsets[[1]], captured_offsets[[2]])
    expect_equal(captured_offsets[[1]], captured_offsets[[3]])
    expect_equal(captured_offsets[[1]], captured_offsets[[4]])
    expect_length(captured_offsets[[5]], nrow(system_two) + 1)
  })
})
