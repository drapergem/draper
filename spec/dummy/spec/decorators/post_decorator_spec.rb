require 'rails_helper'

describe PostDecorator do
  let(:decorator) { PostDecorator.new(object) }
  let(:object) { Post.create }

  it "can use built-in helpers" do
    expect(decorator.truncated).to eq "Once upon a..."
  end

  it "can use built-in private helpers" do
    expect(decorator.html_escaped).to eq "&lt;script&gt;danger&lt;/script&gt;"
  end

  it "can use user-defined helpers from app/helpers" do
    expect(decorator.hello_world).to eq "Hello, world!"
  end

  it "can be passed to path helpers" do
    expect(helpers.post_path(decorator)).to eq "/en/posts/#{object.id}"
  end

  it "can use path helpers with its model" do
    expect(decorator.path_with_model).to eq "/en/posts/#{object.id}"
  end

  it "can use path helpers with its id" do
    expect(decorator.path_with_id).to eq "/en/posts/#{object.id}"
  end

  it "can be passed to url helpers" do
    expect(helpers.post_url(decorator)).to eq "http://www.example.com:12345/en/posts/#{object.id}"
  end

  it "can use url helpers with its model" do
    expect(decorator.url_with_model).to eq "http://www.example.com:12345/en/posts/#{object.id}"
  end

  it "can use url helpers with its id" do
    expect(decorator.url_with_id).to eq "http://www.example.com:12345/en/posts/#{object.id}"
  end

  it "can be passed implicitly to url_for" do
    expect(decorator.link).to eq "<a href=\"/en/posts/#{object.id}\">#{object.id}</a>"
  end

  it "serializes overriden attributes" do
    expect(decorator.serializable_hash["updated_at"]).to be :overridden
  end

  it "serializes to JSON" do
    json = decorator.to_json
    expect(json).to match /"updated_at":"overridden"/
  end

  it "serializes to XML" do
    xml = Capybara.string(decorator.to_xml)
    expect(xml).to have_css "post > updated-at", text: "overridden"
  end

  it "uses a test view context from BaseController" do
    expect(Draper::ViewContext.current.controller).to be_an BaseController
  end

  describe 'Global ID' do
    it { expect(GlobalID::Locator.locate decorator.to_gid).to eq decorator }
    it { expect(GlobalID::Locator.locate decorator.to_gid).to be_decorated }
    it { expect(GlobalID::Locator.locate object.to_gid).not_to be_decorated }
    it { expect(GlobalID::Locator.locate_many [decorator.to_gid], ignore_missing: true).to contain_exactly(be_decorated) }

    it "locates many with the decorator class that .find uses" do
      stub_const "SpecialPostDecorator", Class.new(Draper::Decorator) { decorates :post; decorates_finders; delegate :id }
      gid = SpecialPostDecorator.new(object).to_gid

      expect(GlobalID::Locator.locate_many([gid], ignore_missing: true).map(&:class)).to eq [SpecialPostDecorator]
    end

    it "locates many without the model's collection decorator" do
      stub_const "PostsDecorator", Class.new(Draper::CollectionDecorator) { def decorator_class; CommentDecorator; end }

      expect(GlobalID::Locator.locate_many([decorator.to_gid], ignore_missing: true).map(&:class)).to eq [PostDecorator]
    end

    it "locates many by a custom primary key" do
      stub_const "Tag", Class.new(ApplicationRecord) { self.table_name = "comments"; self.primary_key = "post_id" }
      stub_const "TagDecorator", Class.new(Draper::Decorator) { decorates :tag; delegate :id }
      gid = Tag.create!(post_id: object.id).decorate.to_gid

      expect(GlobalID::Locator.locate_many([gid], ignore_missing: true).map(&:class)).to eq [TagDecorator]
    end

    it "locates with a custom .find when the object class can't be inferred" do
      stub_const "CustomFindDecorator", Class.new(Draper::Decorator) { delegate :id; def self.find(id); id.is_a?(Array) ? Post.find(id).map { |post| new(post) } : new(Post.find(id)); end }
      gid = CustomFindDecorator.new(object).to_gid

      expect(GlobalID::Locator.locate(gid)).to be_a CustomFindDecorator
      expect(GlobalID::Locator.locate_many([gid], ignore_missing: true)).to contain_exactly(be_a(CustomFindDecorator))
    end

    it "keeps other queries on the model undecorated" do
      expect(CommentDecorator.where(id: 1)).to be_a ActiveRecord::Relation
      expect(CommentDecorator.where("id" => 1)).to be_a ActiveRecord::Relation
      expect(CommentDecorator.where.not(id: 1)).to be_a ActiveRecord::Relation
    end

    it { expect(GlobalID::Locator.locate_signed decorator.to_sgid).to eq decorator }
    it { expect(GlobalID::Locator.locate_signed decorator.to_sgid).to be_decorated }
    it { expect(GlobalID::Locator.locate_signed object.to_sgid).not_to be_decorated }
  end
end
