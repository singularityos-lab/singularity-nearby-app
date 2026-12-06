using Gtk;
using Singularity.Widgets;

namespace Singularity.Apps.Nearby {

    public class ScreenView : Box {
        private Label name_label;
        private Label status_label;
        private Button show_btn;
        private Label problem;
        private string screen_id = "";
        private bool connecting = false;
        private const uint CONNECT_LIMIT = 60;

        public ScreenView() {
            Object(orientation: Orientation.VERTICAL, spacing: 0);

            var page = new Box(Orientation.VERTICAL, 18);
            page.add_css_class("nearby-page");
            Singularity.Widgets.apply_titlebar_inset(page);

            var header = new Box(Orientation.HORIZONTAL, 18);
            var icon = new Image.from_icon_name(Singularity.Widgets.large_icon_name("video-display-symbolic"));
            icon.pixel_size = 88;
            header.append(icon);
            var titles = new Box(Orientation.VERTICAL, 4);
            titles.valign = Align.CENTER;
            titles.hexpand = true;
            name_label = new Label("");
            name_label.xalign = 0;
            name_label.add_css_class("title-1");
            name_label.ellipsize = Pango.EllipsizeMode.END;
            titles.append(name_label);
            status_label = new Label("");
            status_label.xalign = 0;
            status_label.add_css_class("dim-label");
            titles.append(status_label);
            header.append(titles);
            page.append(header);

            var actions = new Box(Orientation.HORIZONTAL, 8);
            actions.add_css_class("nearby-actions");
            show_btn = new Button();
            show_btn.add_css_class("pill");
            show_btn.add_css_class("suggested-action");
            show_btn.clicked.connect(() => toggle());
            actions.append(show_btn);
            page.append(actions);

            problem = new Label("");
            problem.xalign = 0;
            problem.wrap = true;
            problem.add_css_class("error");
            problem.visible = false;
            page.append(problem);

            var scroll = new ScrolledWindow();
            scroll.hscrollbar_policy = PolicyType.NEVER;
            scroll.vexpand = true;
            scroll.child = new Singularity.Widgets.Clamp(page, 680);
            append(scroll);

            var screens = ScreenTargets.get_default();
            screens.changed.connect(() => update());
            screens.failed.connect((reason) => {
                connecting = false;
                update();
                problem.label = _("Could not show the screen: %s").printf(reason);
                problem.visible = true;
            });
        }

        public void show_screen(string id) {
            screen_id = id;
            connecting = false;
            problem.visible = false;
            update();
        }

        private ScreenTarget? target() {
            foreach (var t in ScreenTargets.get_default().targets()) {
                if (t.id == screen_id) return t;
            }
            return null;
        }

        private void update() {
            var t = target();
            if (t == null) {
                status_label.label = _("No longer found on the network");
                show_btn.sensitive = false;
                return;
            }
            bool shown = ScreenTargets.get_default().is_showing(t);
            if (shown) connecting = false;
            name_label.label = t.name;
            if (connecting) {
                status_label.label = _("Connecting…");
                show_btn.label = _("Show Your Screen");
                show_btn.sensitive = false;
                return;
            }
            status_label.label = shown ? _("Showing your screen") : t.description();
            show_btn.label = shown ? _("Stop Showing") : _("Show Your Screen");
            show_btn.sensitive = true;
        }

        private void toggle() {
            var t = target();
            if (t == null) return;
            var screens = ScreenTargets.get_default();
            problem.visible = false;
            if (screens.is_showing(t)) {
                screens.stop.begin();
                return;
            }
            connecting = true;
            update();
            string id = t.id;
            screens.show.begin(t);
            Timeout.add_seconds(CONNECT_LIMIT, () => {
                if (screen_id == id && connecting) {
                    connecting = false;
                    update();
                }
                return Source.REMOVE;
            });
        }
    }
}
