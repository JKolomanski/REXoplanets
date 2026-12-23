describe("plot_star_system", {
  it("returns a ggplot2 object", {
    test_data = data.frame(
      pl_orbsmax = c(1, 1.52, 6.00),
      pl_dens    = c(6.43, 3.93, 1.33),
      pl_rade    = c(1.000, 2.114, 10.000)
    )

    expect_s3_class(plot_star_system(test_data), "ggplot")
  })

  it("uses provided orbit_offsets consistently across calls", {
    test_data = data.frame(
      pl_orbsmax = c(1, 1.52, 6.00),
      pl_dens    = c(6.43, 3.93, 1.33),
      pl_rade    = c(1.000, 2.114, 10.000)
    )
    offsets = c(0.5, 1.5, 2.5)

    plot_no_hz = plot_star_system(test_data, orbit_offsets = offsets)
    plot_with_hz = plot_star_system(
      test_data,
      habitable_zone = c(0.95, 1.37),
      show_legend = TRUE,
      orbit_offsets = offsets
    )

    expect_equal(plot_no_hz[["data"]][["orbit_offset"]], c(0, offsets))
    expect_equal(plot_with_hz[["data"]][["orbit_offset"]], c(0, offsets))
  })

  it("validates orbit_offsets length and missing values", {
    test_data = data.frame(
      pl_orbsmax = c(1, 1.52),
      pl_dens    = c(6.43, 3.93),
      pl_rade    = c(1.000, 2.114)
    )

    expect_error(plot_star_system(test_data, orbit_offsets = c(0.5)))
    expect_error(plot_star_system(test_data, orbit_offsets = c(0.5, NA_real_)))
  })
})
