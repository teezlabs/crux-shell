// @ts-check
import { defineConfig } from "astro/config";
import starlight from "@astrojs/starlight";

// Built into site/docs by .github/workflows/pages.yml, so it lives under the landing page.
export default defineConfig({
  site: "https://teezlabs.github.io",
  base: "/crux-shell/docs",
  integrations: [
    starlight({
      title: "crux",
      description: "Docs for crux, a Quickshell desktop shell for Hyprland.",
      logo: { src: "./src/assets/logo.svg" },
      favicon: "/favicon.svg",
      customCss: ["./src/styles/crux.css"],
      components: {
        ThemeProvider: "./src/components/ThemeProvider.astro",
        ThemeSelect: "./src/components/ThemeSelect.astro",
      },
      head: [{ tag: "link", attrs: { rel: "stylesheet", href: "/crux-shell/docs/fonts.css" } }],
      social: [
        { icon: "github", label: "GitHub", href: "https://github.com/teezlabs/crux-shell" },
      ],
      editLink: {
        baseUrl: "https://github.com/teezlabs/crux-shell/edit/main/site-docs/",
      },
      sidebar: [
        {
          label: "Start here",
          items: [
            { label: "Overview", slug: "index" },
            { label: "Install", slug: "guides/install" },
            { label: "Login screen", slug: "guides/login-screen" },
          ],
        },
        {
          label: "Reference",
          items: [
            { label: "IPC", slug: "reference/ipc" },
            { label: "Settings", slug: "reference/settings" },
          ],
        },
      ],
    }),
  ],
});
