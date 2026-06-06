#!/usr/bin/env ruby
require 'net/http'
require 'uri'
require 'fileutils'

# List of country codes (ISO 3166-1 alpha-2)
country_codes = %w(
  AD AE AF AG AI AL AM AO AQ AR AS AT AU AW AX AZ
  BA BB BD BE BF BG BH BI BJ BL BM BN BO BQ BR BS BT BV BW BY BZ
  CA CC CD CF CG CH CI CK CL CM CN CO CR CU CV CW CX CY CZ
  DE DJ DK DM DO DZ
  EC EE EG EH ER ES ES-ML ET
  FI FJ FK FM FO FR
  GA GB GD GE GF GG GH GI GL GM GN GP GQ GR GS GT GU GW GY
  HK HM HN HR HT HU
  ID IE IL IM IN IO IQ IR IS IT
  JE JM JO JP
  KE KG KH KI KM KN KP KR KW KY KZ
LA LB LC LI LK LR LS LT LU LV LY
  MA MC MD ME MF MG MH MK ML MM MN MO MP MQ MR MS MT MU MV MW MX MY MZ
  NA NC NE NF NG NI NL NO NP NR NU NZ
  OM
  PA PE PF PG PH PK PL PM PN PR PS PT PW PY
  QA
  RE RO RS RU RW
  SA SB SC SD SE SG SH SI SJ SK SL SM SN SO SR SS ST SV SX SZ
  TC TD TF TG TH TJ TK TL TM TN TO TR TT TV TW TZ
  UA UG UM US UY UZ
  VA VC VE VG VI VN VU
  WF WS XK
  YE YT
  ZA ZM ZW
)

# Required icon resolutions
resolutions = [16, 32, 48, 128]

# Directory to save the downloaded SVGs and generated PNGs
output_dir = "icons"
FileUtils.mkdir_p(output_dir)

# Process each country code
country_codes.each do |code|
  svg_url = "https://hatscripts.github.io/circle-flags/flags/#{code.downcase}.svg"
  puts "Processing country code #{code} (#{svg_url})..."
  
  begin
    uri = URI(svg_url)
    response = Net::HTTP.get_response(uri)
    
    if response.code.to_i != 200
      puts "  Not found for #{code} (HTTP #{response.code}). Skipping..."
      next
    end
    
    svg_content = response.body
    svg_file = File.join(output_dir, "#{code.downcase}.svg")
    File.write(svg_file, svg_content)
    puts "  Downloaded SVG saved as #{svg_file}"
    
    # Convert the SVG to PNG icons at required resolutions
    resolutions.each do |size|
      png_file = File.join(output_dir, "#{code.downcase}_#{size}.png")
      # Using rsvg-convert to generate a PNG at the given size.
      command = "rsvg-convert -w #{size} -h #{size} -o #{png_file} #{svg_file}"
      system(command)
      if $?.exitstatus != 0
        puts "  Failed to convert #{svg_file} to #{size}px. (Check that rsvg-convert is installed.)"
      else
        puts "  Created icon #{png_file}"
      end
    end

  rescue StandardError => e
    puts "  Error processing #{code}: #{e.message}"
    next
  end
end

puts "Processing complete. Check the #{output_dir} folder for the icons."

# --- Generate Default Icons ---
puts "\nGenerating default icons..."

# SVG content for a simple question mark icon
default_svg_content = <<-SVG
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">
  <circle cx="50" cy="50" r="48" stroke="black" stroke-width="4" fill="lightgray" />
  <text x="50" y="72" font-size="60" text-anchor="middle" font-family="sans-serif" font-weight="bold" fill="black">?</text>
</svg>
SVG

default_svg_file = File.join(output_dir, "default.svg")
File.write(default_svg_file, default_svg_content)
puts "  Created default SVG: #{default_svg_file}"

# Convert the default SVG to PNG icons at required resolutions
resolutions.each do |size|
  png_file = File.join(output_dir, "default_#{size}.png")
  command = "rsvg-convert -w #{size} -h #{size} -o #{png_file} #{default_svg_file}"
  system(command)
  if $?.exitstatus != 0
    puts "  Failed to convert #{default_svg_file} to #{size}px. (Check that rsvg-convert is installed.)"
  else
    puts "  Created default icon: #{png_file}"
  end
end

puts "Default icon generation complete."
