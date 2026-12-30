// Linux smoke test for the renderer's private GTK widgets. From the repository root:
// cc -I Sources/CAdwaita -I Sources/CAdwaita/include scripts/adwaita-native-smoke.c $(pkg-config --cflags --libs libadwaita-1 webkitgtk-6.0) -lm -o /tmp/adwaita-native-smoke
// GDK_BACKEND=x11 GSK_RENDERER=cairo xvfb-run -a /tmp/adwaita-native-smoke
#include "shim.c"
#include <assert.h>
#include <math.h>
static void release_node(OmniAdwNode *node) {
  g_object_unref(g_object_ref_sink(node->widget));
  omni_adw_node_free(node);
}

static int commits;
static void record_change(int32_t action_id, const char *value, void *context) {
  assert(action_id == 1);
  assert(strcmp(value, "gopher://example.org") == 0);
  ++commits;
}

static void check_native_selection(void) {
  const char *labels[] = {"Agent", "IDE"};
  const int32_t ids[] = {2, 3};
  OmniAdwNode *segments = omni_adw_segmented_new("Mode", labels, ids, 0, 2);
  GtkToggleButton *first = GTK_TOGGLE_BUTTON(gtk_widget_get_first_child(segments->widget));
  GtkToggleButton *second = GTK_TOGGLE_BUTTON(gtk_widget_get_last_child(segments->widget));
  assert(gtk_toggle_button_get_active(first) && !gtk_toggle_button_get_active(second));
  gtk_toggle_button_set_active(second, TRUE);
  assert(!gtk_toggle_button_get_active(first) && gtk_toggle_button_get_active(second));
  release_node(segments);

  OmniAdwNode *row = omni_adw_button_new("Session", 42);
  omni_adw_node_add_css_class(row, "flat omni-choice omni-chat omni-selected");
  GtkWidget *box = gtk_button_get_child(GTK_BUTTON(row->widget));
  assert(GTK_IS_BOX(box));
  assert(GTK_IS_IMAGE(gtk_widget_get_first_child(box)));
  assert(GTK_IS_IMAGE(gtk_widget_get_last_child(box)));
  assert(gtk_widget_get_state_flags(row->widget) & GTK_STATE_FLAG_SELECTED);
  GtkWidget *label = gtk_widget_get_next_sibling(gtk_widget_get_first_child(box));
  assert(strcmp(gtk_label_get_text(GTK_LABEL(label)), "Session") == 0);
  release_node(row);
  OmniAdwNode *home = omni_adw_button_new("Home", 44);
  omni_adw_button_set_content(home, "house", "", "", "");
  omni_adw_node_set_metadata(home, "home-button", "Go Home");
  gtk_test_accessible_assert_role(home->widget, GTK_ACCESSIBLE_ROLE_BUTTON);
  gtk_test_accessible_assert_property(home->widget, GTK_ACCESSIBLE_PROPERTY_LABEL, "Go Home");
  assert(!gtk_test_accessible_has_relation(GTK_ACCESSIBLE(home->widget), GTK_ACCESSIBLE_RELATION_LABELLED_BY));
  release_node(home);

  OmniAdwNode *tile = omni_adw_button_new("Review", 43);
  omni_adw_button_set_content(tile, "eye.fill", "Review", "Inspect the diff", "checkmark");
  GtkWidget *column = gtk_button_get_child(GTK_BUTTON(tile->widget));
  assert(GTK_IS_BOX(column));
  assert(GTK_IS_IMAGE(gtk_widget_get_first_child(gtk_widget_get_first_child(column))));
  assert(strcmp(gtk_label_get_text(GTK_LABEL(gtk_widget_get_last_child(column))), "Inspect the diff") == 0);
  release_node(tile);
  OmniAdwNode *prose = omni_adw_text_new("**Review** <b> & `code` *");
  omni_adw_node_add_css_class(prose, "omni-prose");
  assert(strcmp(gtk_label_get_text(GTK_LABEL(prose->widget)), "Review <b> & code *") == 0);
  assert(gtk_label_get_selectable(GTK_LABEL(prose->widget)));
  release_node(prose);
  OmniAdwNode *diff = omni_adw_text_new("- <old>\n+ **literal**");
  omni_adw_node_add_css_class(diff, "omni-code");
  assert(strcmp(gtk_label_get_text(GTK_LABEL(diff->widget)), "- <old>\n+ **literal**") == 0);
  release_node(diff);
  puts("symbolic buttons, selected rows, escaped Markdown and literal diff passed");
}

static void check_root_layout(void) {
  OmniAdwApp app = {0};
  OmniAdwNode *root = omni_adw_entry_new("Name", "Assistant", 1);
  omni_adw_node_set_metadata(root, "rename", "Name");
  omni_adw_node_apply_layout(root, -1, -1, -1, -1, 24, 12, 24, 12, -1);
  GtkWidget *entry = g_object_ref_sink(root->widget);
  omni_adw_app_set_root_focused(&app, root, 1);
  assert(gtk_widget_get_margin_top(entry) == 24);
  assert(gtk_widget_get_margin_end(entry) == 12);
  int minimum = 0;
  gtk_widget_measure(entry, GTK_ORIENTATION_HORIZONTAL, -1, &minimum, NULL, NULL, NULL);
  assert(minimum < 280);

  OmniAdwNode *next = omni_adw_box_new(1, 0);
  omni_adw_node_apply_layout(next, -1, -1, -1, -1, 8, 16, 8, 16, -1);
  GtkWidget *box = g_object_ref_sink(next->widget);
  assert(omni_adw_app_replace_node(&app, "rename", next, 0));
  assert(app.content == box);
  assert(gtk_widget_get_margin_bottom(box) == 8);
  assert(gtk_widget_get_margin_start(box) == 16);
  g_object_unref(entry);
  g_object_unref(box);
}

static void check_editing(void) {
  OmniAdwNode *node = omni_adw_entry_new("Address", "old", 1);
  GtkWidget *entry = node->widget;
  OmniAdwApp app = {
    .header_entry = entry, .content = entry, .header_entry_action_id = 1,
    .header_entry_text = "old", .text_callback = record_change
  };
  omni_adw_node_set_metadata(node, "root.entry", "Address");
  // Accessibility and layout wrappers reuse the same entry under other names.
  omni_adw_node_set_metadata(node, "address-field", "Address");
  omni_adw_node_set_metadata(node, "root.padding", "Address");
  sync_header_entry(&app);
  gtk_editable_set_text(GTK_EDITABLE(entry), "gopher://example.org");
  sync_header_entry(&app);
  assert(strcmp(gtk_editable_get_text(GTK_EDITABLE(entry)), "gopher://example.org") == 0);
  assert(omni_adw_app_update_node(&app, "root.entry", 3, "old", 0) == 1);
  assert(strcmp(gtk_editable_get_text(GTK_EDITABLE(entry)), "gopher://example.org") == 0);
  assert(handle_entry_readline_key(&app, entry, GDK_KEY_a, GDK_CONTROL_MASK));
  int start, end;
  assert(gtk_editable_get_selection_bounds(GTK_EDITABLE(entry), &start, &end));
  assert(start == 0 && end == (int)strlen("gopher://example.org"));
  gint64 deadline = g_get_monotonic_time() + 500000;
  while (!commits && g_get_monotonic_time() < deadline) {
    g_main_context_iteration(NULL, FALSE);
    g_usleep(1000);
  }
  assert(commits == 1);
  assert(omni_adw_app_update_node(&app, "root.entry", 3, "from model", 0) == 1);
  assert(!g_object_get_data(G_OBJECT(entry), "omni-pending-text-source"));
  gtk_editable_set_text(GTK_EDITABLE(entry), "pending");
  app.header_entry_action_id = 2;
  app.header_entry_text = "replacement";
  sync_header_entry(&app);
  assert(!g_object_get_data(G_OBJECT(entry), "omni-pending-text-source"));
  assert(!g_object_get_data(G_OBJECT(entry), "omni-pending-text-value"));
  assert(strcmp(gtk_editable_get_text(GTK_EDITABLE(entry)), "replacement") == 0);
  release_node(node);
  OmniAdwNode *before = omni_adw_entry_new("Address", "old", 1);
  OmniAdwNode *after = omni_adw_entry_new("Address", "old", 1);
  omni_adw_node_set_metadata(before, "address", "Address");
  omni_adw_node_set_metadata(after, "address", "Address");
  wire_actions(before->widget, &app);
  wire_actions(after->widget, &app);
  gtk_editable_set_text(GTK_EDITABLE(before->widget), "gopher://example.org");
  gtk_editable_select_region(GTK_EDITABLE(before->widget), 4, 8);
  omni_transfer_entry_edit(before->widget, after->widget);
  assert(!g_object_get_data(G_OBJECT(before->widget), "omni-pending-text-source"));
  assert(gtk_editable_get_selection_bounds(GTK_EDITABLE(after->widget), &start, &end));
  assert(start == 4 && end == 8);
  omni_entry_commit_text_now(after->widget);
  assert(commits == 2);
  release_node(before);
  release_node(after);
  puts("pending input, selection, commit and entry replacement passed");
}

static void unexpected_callback(int32_t action_id, void *context) {
  assert(!"Programmatic updates should not dispatch a user action");
}

static void check_programmatic_updates(void) {
  OmniAdwApp app = { .callback = unexpected_callback, .text_callback = record_change };
  OmniAdwNode *toggle = omni_adw_toggle_new("Visible", FALSE, 1);
  app.content = toggle->widget;
  g_object_set_data(G_OBJECT(toggle->widget), "omni-app", &app);
  omni_adw_node_set_metadata(toggle, "root.toggle", "Visible");
  assert(omni_adw_app_update_node(&app, "root.toggle", 2, "Visible", TRUE) == 1);
  assert(gtk_check_button_get_active(GTK_CHECK_BUTTON(toggle->widget)));
  release_node(toggle);

  OmniAdwNode *editor = omni_adw_text_view_new("before", 1);
  app.content = editor->widget;
  g_object_set_data(G_OBJECT(editor->widget), "omni-app", &app);
  omni_adw_node_set_metadata(editor, "root.editor", "Editor");
  assert(omni_adw_app_update_node(&app, "root.editor", 4, "after", 0) == 1);
  assert(gtk_text_buffer_get_char_count(gtk_text_view_get_buffer(GTK_TEXT_VIEW(editor->widget))) == 5);
  release_node(editor);
  puts("programmatic toggle and editor updates passed");
}

static void check_material_backdrop(void) {
  GtkWidget *window = gtk_window_new();
  GtkWidget *overlay = gtk_overlay_new();
  GtkWidget *base = gtk_label_new("Pattern behind the glass");
  gtk_window_set_child(GTK_WINDOW(window), overlay);
  gtk_overlay_set_child(GTK_OVERLAY(overlay), base);
  OmniAdwNode *surface = omni_adw_frame_new("omni-bg-material-thin", 0);
  GtkWidget *label = gtk_label_new("Foreground");
  gtk_box_append(GTK_BOX(surface->widget), label);
  gtk_overlay_add_overlay(GTK_OVERLAY(overlay), surface->widget);
  gtk_window_present(GTK_WINDOW(window));
  OmniMaterial *material = (OmniMaterial *)surface->widget;
  assert(material->backdrop != NULL);
  assert(gtk_widget_paintable_get_widget(GTK_WIDGET_PAINTABLE(material->backdrop)) == base);
  assert(gtk_widget_get_opacity(label) == 1.0);
  assert(gtk_widget_get_opacity(surface->widget) == 1.0);
  GtkWidget *thick = omni_frame_box("omni-bg-material-thick", 0);
  assert(((OmniMaterial *)thick)->blur > material->blur);
  g_object_unref(g_object_ref_sink(thick));
  gtk_widget_set_visible(surface->widget, FALSE);
  assert(material->backdrop == NULL);
  gtk_widget_set_visible(surface->widget, TRUE);
  assert(material->backdrop != NULL);
  gtk_window_destroy(GTK_WINDOW(window));
  omni_adw_node_free(surface);
  puts("material backdrop, foreground opacity and remapping passed");
}

static void check_crt_effects(void) {
  cairo_surface_t *image = cairo_image_surface_create(CAIRO_FORMAT_ARGB32, 120, 90);
  cairo_t *cr = cairo_create(image);
  for (int mask = 0; mask <= 3; ++mask) {
    cairo_set_source_rgb(cr, 1, 1, 1);
    cairo_paint(cr);
    omni_crt_draw(NULL, cr, 120, 90, GINT_TO_POINTER(mask));
    cairo_surface_flush(image);
    uint32_t *pixels = (uint32_t *)cairo_image_surface_get_data(image);
    assert((pixels[45 * 120 + 60] < pixels[46 * 120 + 60]) == !!(mask & 1));
    assert((pixels[1 * 120] < pixels[46 * 120 + 60]) == !!(mask & 2));
  }
  cairo_destroy(cr);
  cairo_surface_destroy(image);

  OmniAdwNode *screen = omni_adw_crt_new(omni_adw_button_new("Open", 7), 2, 1, 1);
  GtkWidget *base = gtk_overlay_get_child(GTK_OVERLAY(screen->widget));
  GtkWidget *raster = gtk_widget_get_last_child(screen->widget);
  assert(gtk_widget_has_css_class(base, "omni-amber"));
  assert(gtk_widget_get_can_target(base));
  assert(GTK_IS_DRAWING_AREA(raster) && !gtk_widget_get_can_target(raster));
  release_node(screen);
  puts("CRT scanlines, vignette, phosphor and hit testing passed");
}

static int idle_ticks;
static void record_idle_tick(void *context) {
  (void)context;
  ++idle_ticks;
}

static void check_css_and_index_fast_paths(void) {
  omni_adw_begin_css_batch();
  omni_adw_register_dynamic_css(".omni-smoke-batch-a { color: #123456; }");
  omni_adw_register_dynamic_css(".omni-smoke-batch-b { color: #654321; }");
  assert(omni_dynamic_css_dirty == TRUE);
  omni_adw_end_css_batch();
  assert(omni_dynamic_css_dirty == FALSE);
  // Repeated registration of an existing rule must not mark CSS dirty.
  omni_adw_register_dynamic_css(".omni-smoke-batch-a { color: #123456; }");
  assert(omni_dynamic_css_dirty == FALSE);

  omni_adw_set_color_scheme("dark");
  assert(omni_semantic_color_dark_state == 1);
  GtkCssProvider *first_provider = omni_semantic_color_provider;
  omni_adw_set_color_scheme("dark");
  assert(omni_semantic_color_provider == first_provider);

  OmniAdwApp app = {0};
  app.widgets_by_name = g_hash_table_new_full(g_str_hash, g_str_equal, g_free, NULL);
  app.widgets_by_action_id = g_hash_table_new(g_direct_hash, g_direct_equal);
  OmniAdwNode *box = omni_adw_box_new(1, 0);
  OmniAdwNode *label = omni_adw_text_new("Initial");
  omni_adw_node_set_metadata(label, "root.leaf", "Initial");
  OmniAdwNode *button = omni_adw_button_new("Go", 77);
  omni_adw_node_set_metadata(button, "root.go", "Go");
  omni_adw_node_append(box, label);
  omni_adw_node_append(box, button);
  GtkWidget *box_widget = g_object_ref_sink(box->widget);
  omni_adw_app_set_root_focused(&app, box, 77);
  assert(g_hash_table_lookup(app.widgets_by_name, "root-leaf") != NULL);
  assert(g_hash_table_lookup(app.widgets_by_action_id, GINT_TO_POINTER(77)) != NULL);
  assert(omni_adw_app_update_node(&app, "root.leaf", 0, "Fast", 0) == 1);

  OmniAdwNode *replacement = omni_adw_text_new("Swapped");
  omni_adw_node_set_metadata(replacement, "root.leaf", "Swapped");
  assert(omni_adw_app_replace_node(&app, "root.leaf", replacement, 77) == 1);
  assert(omni_adw_app_update_node(&app, "root.leaf", 0, "SwappedAgain", 0) == 1);
  g_object_unref(box_widget);
  g_hash_table_destroy(app.widgets_by_name);
  g_hash_table_destroy(app.widgets_by_action_id);

  idle_ticks = 0;
  uint32_t idle_id = omni_adw_app_schedule_idle(NULL, record_idle_tick, NULL);
  assert(idle_id != 0);
  while (!idle_ticks && g_main_context_pending(NULL)) {
    g_main_context_iteration(NULL, FALSE);
  }
  assert(idle_ticks == 1);
  puts("CSS batching, color scheme cache, widget index and idle wakeup passed");
}

static void check_list_icons(void) {
  const char *labels[] = { "Warning", "Folder" };
  const int32_t actions[] = { 0, 7 };
  OmniAdwNode *list = omni_adw_plain_list_new(labels, actions, NULL, NULL, NULL, NULL, 2);
  for (int i = 0; i < 2; i++) {
    omni_adw_list_row_set_symbol(list, i, i ? "folder" : "exclamationmark.triangle");
    GtkWidget *child = gtk_list_box_row_get_child(gtk_list_box_get_row_at_index(GTK_LIST_BOX(list->widget), i));
    GtkWidget *box = GTK_IS_BUTTON(child) ? gtk_button_get_child(GTK_BUTTON(child)) : child;
    assert(GTK_IS_BOX(box));
    assert(GTK_IS_IMAGE(gtk_widget_get_first_child(box)));
    assert(strcmp(gtk_label_get_text(GTK_LABEL(gtk_widget_get_last_child(box))), labels[i]) == 0);
  }
  release_node(list);
  printf("list row icons with and without an action smoke passed\n");
}

static int32_t last_action;
static void record_action(int32_t action_id, void *context) {
  (void)context;
  last_action = action_id;
}

static char last_text[64];
static void record_text(int32_t action_id, const char *value, void *context) {
  (void)action_id;
  (void)context;
  g_strlcpy(last_text, value, sizeof(last_text));
}

static void spin(int milliseconds) {
  gint64 deadline = g_get_monotonic_time() + milliseconds * 1000;
  while (g_get_monotonic_time() < deadline) {
    if (!g_main_context_iteration(NULL, FALSE)) g_usleep(1000);
  }
}

static OmniAdwNode *named(OmniAdwNode *node, const char *id) {
  omni_adw_node_set_metadata(node, id, NULL);
  return node;
}

// A list row followed by a header whose button closes the sheet, like History.
static OmniAdwNode *list_sheet(int row_id, int done_id) {
  OmniAdwNode *sheet = named(omni_adw_box_new(1, 0), "sheet");
  omni_adw_node_append(sheet, named(omni_adw_button_new("First entry", row_id), "sheet.row"));
  OmniAdwNode *bar = named(omni_adw_box_new(0, 0), "sheet.bar");
  omni_adw_node_append(bar, named(omni_adw_button_new("Done", done_id), "sheet.bar.done"));
  omni_adw_node_append(sheet, bar);
  return sheet;
}

static OmniAdwNode *entry_sheet(const char *text, int save_id, int entry_id) {
  OmniAdwNode *sheet = named(omni_adw_box_new(1, 0), "sheet");
  omni_adw_node_append(sheet, named(omni_adw_button_new("Cancel", 5), "sheet.cancel"));
  if (save_id) omni_adw_node_append(sheet, named(omni_adw_button_new("Save", save_id), "sheet.save"));
  omni_adw_node_append(sheet, named(omni_adw_entry_new("Title", text, entry_id), "sheet.title"));
  return sheet;
}

static void check_sheets(void) {
  GtkWidget *window = adw_window_new();
  GtkWidget *body = gtk_box_new(GTK_ORIENTATION_VERTICAL, 0);
  gtk_box_append(GTK_BOX(body), gtk_entry_new());
  gtk_window_set_default_size(GTK_WINDOW(window), 700, 600);
  adw_window_set_content(ADW_WINDOW(window), body);
  OmniAdwApp app = { .window = window, .body_slot = body, .callback = record_action, .text_callback = record_text };
  gtk_window_present(GTK_WINDOW(window));
  spin(200);

  // Rebuilding in full hands the first Done ID to a list row. Closing must not open the row.
  omni_adw_app_present_modal(&app, list_sheet(15, 16), "Sheet");
  omni_adw_app_present_modal(&app, list_sheet(16, 20), "Sheet");
  last_action = 0;
  adw_dialog_close(app.modal_dialog);
  spin(500);
  assert(last_action == 20);
  assert(!app.modal_dialog);

  // The same when only part of the sheet is replaced.
  omni_adw_app_present_modal(&app, list_sheet(15, 16), "Sheet");
  OmniAdwNode *bar = named(omni_adw_box_new(0, 0), "sheet.bar");
  omni_adw_node_append(bar, named(omni_adw_button_new("Done", 21), "sheet.bar.done"));
  assert(omni_adw_app_replace_node(&app, "sheet.bar", bar, 0) == 1);
  last_action = 0;
  adw_dialog_close(app.modal_dialog);
  spin(500);
  assert(last_action == 21);

  // An alert's responses follow the latest build too.
  OmniAdwNode *alert = named(omni_adw_box_new(1, 0), "alert");
  omni_adw_node_append(alert, omni_adw_text_new("Delete?"));
  omni_adw_node_append(alert, omni_adw_button_new("Delete", 30));
  omni_adw_app_present_modal(&app, alert, "Alert");
  assert(ADW_IS_ALERT_DIALOG(app.modal_dialog));
  alert = named(omni_adw_box_new(1, 0), "alert");
  omni_adw_node_append(alert, omni_adw_text_new("Delete both?"));
  omni_adw_node_append(alert, omni_adw_button_new("Delete", 33));
  omni_adw_app_present_modal(&app, alert, "Alert");
  assert(strcmp(adw_alert_dialog_get_heading(ADW_ALERT_DIALOG(app.modal_dialog)), "Delete both?") == 0);
  last_action = 0;
  adw_dialog_close(app.modal_dialog);
  spin(500);
  assert(last_action == 33);

  // Keys are held until the field can take them, then the suggested text is selected once.
  omni_adw_app_present_modal(&app, entry_sheet("suggested", 0, 7), "Sheet");
  assert(app.modal_awaiting_focus);
  spin(600);
  assert(!app.modal_awaiting_focus && !app.modal_replayed_key);
  GtkWidget *entry = find_first_entry_widget(app.modal_accessibility_root);
  assert(app_focused_native_text_widget(&app) == entry);
  int start, end;
  assert(gtk_editable_get_selection_bounds(GTK_EDITABLE(entry), &start, &end) && start == 0 && end == 9);

  // Typing enables Save, which rebuilds the sheet and renumbers the field. The cursor stays.
  gtk_editable_set_text(GTK_EDITABLE(entry), "Blog");
  gtk_editable_set_position(GTK_EDITABLE(entry), 3);
  assert(strcmp(last_text, "Blog") == 0);
  omni_adw_app_present_modal(&app, entry_sheet("Blog", 7, 8), "Sheet");
  GtkWidget *rebuilt = find_first_entry_widget(app.modal_accessibility_root);
  spin(50);
  assert(app_focused_native_text_widget(&app) == rebuilt);
  assert(gtk_editable_get_position(GTK_EDITABLE(rebuilt)) == 3);
  assert(!gtk_editable_get_selection_bounds(GTK_EDITABLE(rebuilt), &start, &end));
  spin(300);
  assert(gtk_editable_get_position(GTK_EDITABLE(rebuilt)) == 3);

  // So does replacing only the part that holds the field.
  OmniAdwNode *title = named(omni_adw_entry_new("Title", "Blog", 9), "sheet.title");
  assert(omni_adw_app_replace_node(&app, "sheet.title", title, 0) == 1);
  spin(50);
  rebuilt = find_first_entry_widget(app.modal_accessibility_root);
  assert(app_focused_native_text_widget(&app) == rebuilt);
  assert(gtk_editable_get_position(GTK_EDITABLE(rebuilt)) == 3);

  // A window update behind the sheet leaves its focus alone.
  omni_adw_app_set_root_focused(&app, named(omni_adw_box_new(1, 0), "root"), 0);
  assert(app_focused_native_text_widget(&app) == rebuilt);
  last_action = 0;
  adw_dialog_close(app.modal_dialog);
  spin(500);
  assert(last_action == 5);
  gtk_window_destroy(GTK_WINDOW(window));
  puts("sheet close actions, alert responses, field focus and cursor passed");
}

static void no_key(int32_t action_id, int32_t kind, uint32_t codepoint, void *context) {
  (void)action_id; (void)kind; (void)codepoint; (void)context;
}

static void type_keys(const char *text) {
  char *argv[] = {"xdotool", "type", "--delay", "15", (char *)text, NULL};
  assert(g_spawn_sync(NULL, argv, NULL, G_SPAWN_SEARCH_PATH, NULL, NULL, NULL, NULL, NULL, NULL));
}

// Real key events, sent before GTK gets to run and so before the sheet can take input.
static void check_early_typing(void) {
  char *tool = g_find_program_in_path("xdotool");
  if (!tool) {
    puts("early typing SKIPPED: xdotool is not installed");
    return;
  }
  g_free(tool);
  GtkWidget *window = adw_window_new();
  GtkWidget *body = gtk_box_new(GTK_ORIENTATION_VERTICAL, 0);
  gtk_window_set_default_size(GTK_WINDOW(window), 700, 600);
  adw_window_set_content(ADW_WINDOW(window), body);
  OmniAdwApp app = {
    .window = window, .body_slot = body, .content = body,
    .callback = record_action, .text_callback = record_text, .key_callback = no_key
  };
  app.key_controller = gtk_event_controller_key_new();
  gtk_event_controller_set_propagation_phase(app.key_controller, GTK_PHASE_CAPTURE);
  g_signal_connect(app.key_controller, "key-pressed", G_CALLBACK(on_key_pressed), &app);
  gtk_widget_add_controller(window, app.key_controller);
  gtk_window_present(GTK_WINDOW(window));
  spin(300);

  omni_adw_app_present_modal(&app, entry_sheet("suggested", 0, 7), "Sheet");
  type_keys("Blog_posts");
  spin(80);
  type_keys("_and_more");
  spin(800);
  assert(strcmp(last_text, "Blog_posts_and_more") == 0);
  assert(!app.modal_replayed_key && g_queue_is_empty(&app.modal_held_keys));

  // Keys held for a sheet that closes go nowhere, including the one already put back.
  adw_dialog_close(app.modal_dialog);
  spin(500);
  strcpy(last_text, "unchanged");
  omni_adw_app_present_modal(&app, entry_sheet("suggested", 0, 7), "Sheet");
  type_keys("lost");
  spin(5);
  adw_dialog_close(app.modal_dialog);
  spin(1500);
  assert(strcmp(last_text, "unchanged") == 0);
  assert(!app.modal_awaiting_focus && !app.modal_replayed_key && g_queue_is_empty(&app.modal_held_keys));
  gtk_window_destroy(GTK_WINDOW(window));
  spin(50);
  puts("keys typed before a sheet is ready passed");
}

// A sheet asked for while the app starts, before it has a window.
static void check_startup_sheet(void) {
  OmniAdwApp *app = omni_adw_app_new("dev.omnikit.smoke", "Smoke", record_action, NULL, NULL, NULL, NULL);
  assert(g_application_register(G_APPLICATION(app->application), NULL, NULL));
  omni_adw_app_present_modal(app, entry_sheet("suggested", 5, 7), "Sheet");
  assert(app->modal_dialog && !app->window);
  g_application_activate(G_APPLICATION(app->application));
  spin(500);
  assert(gtk_widget_get_mapped(GTK_WIDGET(app->modal_dialog)));
  assert(app_focused_native_text_widget(app));
  // A second launch activates the app again and leaves the sheet alone.
  g_application_activate(G_APPLICATION(app->application));
  spin(100);
  assert(gtk_widget_get_mapped(GTK_WIDGET(app->modal_dialog)));
  omni_adw_app_free(app);
  puts("sheet requested before the window exists passed");
}

static void expect_accent(double red, double green, double blue, double text) {
  GtkWidget *label = g_object_ref_sink(gtk_label_new(""));
  GtkStyleContext *style = gtk_widget_get_style_context(label);
  GdkRGBA color;
  assert(gtk_style_context_lookup_color(style, "accent_bg_color", &color));
  assert(fabs(color.red - red) < 0.01 && fabs(color.green - green) < 0.01 && fabs(color.blue - blue) < 0.01);
  assert(gtk_style_context_lookup_color(style, "accent_fg_color", &color));
  assert(fabs(color.green - text) < 0.01);
  g_object_unref(label);
}

static void check_accent(void) {
  omni_adw_set_accent_color("#ffb000");
  expect_accent(1, 0.69, 0, 0);
  omni_adw_set_accent_color("#0a84ff");
  expect_accent(0.04, 0.52, 1, 1);
  omni_adw_set_accent_color(NULL);
  expect_accent(0.21, 0.52, 0.894, 1);
  puts("accent color passed");
}

int main(void) {
  g_setenv("GTK_A11Y", "test", TRUE);
  adw_init();
  check_css_and_index_fast_paths();
  check_material_backdrop();
  check_crt_effects();
  check_native_selection();
  check_root_layout();
  check_editing();
  check_programmatic_updates();
  check_list_icons();
  check_sheets();
  check_early_typing();
  check_startup_sheet();
  check_accent();
  const char *text = "let a = 1;\n    let b = a + 1;\n\nprint(b)";
  OmniAdwNode *short_node = omni_adw_text_new(text);
  GtkWidget *label = short_node->widget;
  assert(GTK_IS_LABEL(label));
  assert(strcmp(gtk_label_get_text(GTK_LABEL(label)), text) == 0);
  omni_adw_node_set_metadata(short_node, "root.text", "Text");
  OmniAdwApp app = { .content = label };
  char *long_text = g_strnfill(17000, '0');
  assert(omni_adw_app_update_node(&app, "root.text", 0, long_text, 0) == 0);
  assert(omni_adw_app_update_node(&app, "root.text", 0, "abc\ndef", 0) == 1);
  assert(strcmp(gtk_label_get_text(GTK_LABEL(label)), "abc\ndef") == 0);
  long_text[4000] = 0;
  assert(omni_adw_app_update_node(&app, "root.text", 0, long_text, 0) == 1);
  gint min = -1, nat = -1;
  gtk_widget_measure(label, GTK_ORIENTATION_HORIZONTAL, -1, &min, &nat, NULL, NULL);
  printf("unbroken 4000-character token: min=%d natural=%d\n", min, nat);
  assert(min < 200);
  long_text[4000] = '0';
  OmniAdwNode *large_node = omni_adw_text_new(long_text);
  assert(GTK_IS_SCROLLED_WINDOW(large_node->widget));
  assert(!gtk_scrolled_window_get_propagate_natural_height(GTK_SCROLLED_WINDOW(large_node->widget)));
  assert(GTK_IS_TEXT_VIEW(gtk_scrolled_window_get_child(GTK_SCROLLED_WINDOW(large_node->widget))));
  omni_adw_node_set_metadata(large_node, "root.text", "Text");
  app.content = large_node->widget;
  assert(omni_adw_app_update_node(&app, "root.text", 0, "abc", 0) == 0);
  release_node(short_node);
  release_node(large_node);
  g_free(long_text);
  printf("multiline content, width and document transition smoke passed\n");
}
