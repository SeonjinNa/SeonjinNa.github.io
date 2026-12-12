require 'liquid'
require 'nokogiri'

source = File.read(File.expand_path('../_layouts/bib.liquid', __dir__))
date_template = source.split('<!-- Journal/Book title and date -->', 2).fetch(1)
                      .split('<!-- Links/Buttons -->', 2).first
entries = [
  { 'type' => 'misc', 'month' => 'dec', 'year' => 2026 },
  { 'type' => 'inproceedings', 'booktitle' => 'Test Conference', 'year' => 2025 },
  { 'type' => 'misc', 'month' => 'sep', 'year' => 2026 },
  { 'type' => 'misc' }
]
template = Liquid::Template.parse("{% for entry in entries %}#{date_template}{% endfor %}")
html = template.render!('entries' => entries)
dates = Nokogiri::HTML.fragment(html).css('.periodical').each_slice(2).map do |periodicals|
  periodicals.first.text.split.join(' ').gsub(' ,', ',')
end
expected = ['Dec 2026', 'In Test Conference, 2025', 'Sep 2026', '']
abort "FAIL: expected #{expected.inspect}, got #{dates.inspect}" unless dates == expected

puts 'PASS: publication dates do not carry over between entries'
