# Site-specific additions for the blog (not part of al-folio).

module Blog
  # Without published posts there is no blog page. Runs before
  # jekyll-paginate-v2, which has the lowest priority.
  class HideEmptyBlog < Jekyll::Generator
    safe true
    priority :low

    def generate(site)
      return unless site.posts.docs.empty?

      site.pages.reject! { |page| page.path == 'blog/index.html' }
    end
  end

  # jekyll-scholar prints "(missing reference)" for an unknown citation key.
  # Stop the build instead, and name the key.
  module StrictCitations
    def cite(keys)
      check_citation_keys(keys)
      super
    end

    def nocite(keys)
      check_citation_keys(keys)
      super
    end

    def cite_details(key, text)
      check_citation_keys([key])
      super
    end

    private

    def check_citation_keys(keys)
      where = "#{context.registers[:page]['path']} (looked in #{bibtex_files.join(', ')})"
      raise Liquid::ArgumentError, "Citation without a key in #{where}" if keys.empty?

      missing = keys.reject { |key| bibliography.key?(key) }
      return if missing.empty?

      raise Liquid::ArgumentError, "Unknown citation key '#{missing.join("', '")}' in #{where}"
    end
  end
end

[Jekyll::Scholar::CiteTag, Jekyll::Scholar::NoCiteTag,
 Jekyll::Scholar::CiteDetailsTag, Jekyll::Scholar::QuoteTag].each do |tag|
  tag.prepend Blog::StrictCitations
end

# jekyll-feed uses site.title, which al-folio sets to "blank" to show the full name.
Jekyll::Hooks.register :pages, :post_render do |page|
  if page.url == '/feed.xml'
    name = page.site.config['blog_name'].encode(xml: :text)
    page.output = page.output.sub('<title type="html">blank</title>') { "<title type=\"html\">#{name}</title>" }
  end
end
