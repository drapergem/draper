source "https://rubygems.org"

gemspec

gem 'puma'

platforms :ruby do
  gem 'sqlite3'
end

platforms :jruby do
  gem "minitest"
  gem "activerecord-jdbcsqlite3-adapter"
end

case rails_version = ENV['RAILS_VERSION']
when nil
  gem 'rails'
when 'edge'
  gem 'rails', github: 'rails/rails'
else
  gem 'rails', "~> #{rails_version}.0"
end

# FIXME: Remove the later condition after `mongoid` supports Rails 8.1
gem 'mongoid' unless
  rails_version == 'edge' || rails_version == '8.1'
gem 'active_model_serializers'

# multi_json < 1.21.2 passes `quirks_mode:` to JSON.parse, which json 3 rejects,
# and multi_json 1.21.2 requires Ruby 3.2.
if RUBY_VERSION < '3.2'
  gem 'json', '< 3'
end

if RUBY_VERSION < '4'
  gem 'turbo-rails'
  gem 'redis', '~> 4.0'
end

# FIXME: Use releases gems after they support Rails 8.1
if rails_version.to_s >= '8.1'
  gem 'mongoid', github: 'mongodb/mongoid', ref: 'eac49f0'
end

# FIXME: Remove after the next mongoid release (will include ostruct dependency)
if RUBY_VERSION > '4.0.0'
  gem 'ostruct'
end
