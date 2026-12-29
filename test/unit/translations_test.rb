# frozen_string_literal: true

# Redmine plugin for Document Management System "Features"
#
# Karel Pičman <karel.picman@kontron.com>
#
# This file is part of Redmine OAuth plugin.
#
# Redmine Custom Workflows plugin is free software: you can redistribute it and/or modify it under the terms of the GNU
# General Public License as published by the Free Software Foundation, either version 3 of the License, or (at your
#  option) any later version.
#
# Redmine Custom Workflows plugin is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without
# even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License
# for more details.
#
# You should have received a copy of the GNU General Public License along with Redmine Custom Workflows plugin. If not,
# see <https://www.gnu.org/licenses/>.

require File.expand_path('../test_helper', __dir__)

# The texts of the languages that are kept complete
class TranslationsTest < ActiveSupport::TestCase
  # Words that are not the term of Redmine, or not the term the other texts use
  OTHER_WORDS = { 'es' => /\btareas?\b/i }.freeze
  LANGUAGES = %w[nl es].freeze

  def test_the_languages_have_every_english_text_with_its_interpolations
    wrong = LANGUAGES.index_with { |locale| differences(texts('en'), texts(locale)) }
    assert_equal({}, wrong.reject { |_, keys| keys.empty? })
  end

  def test_the_spanish_notes_are_translated
    assert_equal 'Para evitar que el objeto se destruya, utilice `return false`.',
                 ::I18n.t(:text_custom_workflow_before_destroy_note, locale: :es)
    assert_match(/\ALos scripts se ejecutan en el contexto del objeto Member/,
                 ::I18n.t(:text_custom_workflow_member_code_note, locale: :es))
  end

  OTHER_WORDS.each do |locale, words|
    define_method("test_#{locale}_uses_one_word_for_every_term") do
      assert_empty(texts(locale).select { |_, text| text.match?(words) })
    end
  end

  private

  # Every text of this plugin in one language: { 'label_x' => 'X', 'label_y.one' => 'Y' }
  def texts(locale)
    flatten(YAML.load_file(File.expand_path("../../config/locales/#{locale}.yml", __dir__))[locale])
  end

  def differences(english, translated)
    english.reject { |key, text| translated.key?(key) && names(text) == names(translated[key]) }.keys
  end

  def names(text) = text.scan(/%\{\w+\}/).uniq.sort

  def flatten(tree, prefix = nil)
    tree.each_with_object({}) do |(key, value), all|
      path = [prefix, key].compact.join('.')
      value.is_a?(Hash) ? all.merge!(flatten(value, path)) : all[path] = value.to_s
    end
  end
end
