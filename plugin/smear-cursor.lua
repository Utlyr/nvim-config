-- 光标拖尾
vim.pack.add({
  "https://github.com/sphamba/smear-cursor.nvim",
})

require('smear_cursor').setup({
    cursor_color = "#aaddff",
    particles_enabled = true,
    legacy_computing_symbols_support = true,
    transparent_bg_fallback_color = "#222222",
    stiffness = 0.5,
    trailing_stiffness = 0.2,
    trailing_exponent = 5,
    damping = 0.6,
    gradient_exponent = 0,
    gamma = 1,
    never_draw_over_target = true,
    hide_target_hack = true,
    particle_spread = 1,
    particles_per_second = 150,
    particles_per_length = 15,
    particle_max_lifetime = 400,
    particle_max_initial_velocity = 20,
    particle_velocity_from_cursor = 0.5,
    particle_damping = 0.15,
    particle_gravity = -50,
    min_distance_emit_particles = 0,
    smear_insert_mode = false,
})
