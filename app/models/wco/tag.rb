
class Wco::Tag
  include Mongoid::Document
  include Mongoid::Timestamps
  store_in collection: 'wco_tags'

  field :slug
  validates :slug, presence: true, uniqueness: { scope: :site_id }
  index({ slug: -1 })

  field :weight, type: :string, default: 'jjj'
  field :external_id, type: :string
  def eid; external_id; end

  belongs_to :parent, class_name: '::Wco::Tag', inverse_of: :sons, optional: true
  has_many :sons,     class_name: '::Wco::Tag', inverse_of: :parent

  belongs_to :site,            class_name: '::Wco::Site',   optional: true, inverse_of: :tags
  belongs_to :sidebar_profile, class_name: 'Wco::Profile',  optional: true
  belongs_to :skip_profile,    class_name: 'Wco::Profile',  optional: true
  has_many :email_filters,     class_name: '::WcoEmail::EmailFilter',       inverse_of: :tag
  has_many :email_templates,   class_name: '::WcoEmail::EmailTemplate',     inverse_of: :tag
  has_many :ajects,            class_name: '::WcoEmail::EmailFilterAction', inverse_of: :aject

  has_and_belongs_to_many :conversations, class_name: '::WcoEmail::Conversation', index: true
  has_and_belongs_to_many :galleries,     class_name: '::Wco::Gallery'
  has_and_belongs_to_many :leads,         class_name: '::Wco::Lead',    index: true
  has_and_belongs_to_many :leadsets,      class_name: '::Wco::Leadset'
  has_and_belongs_to_many :sitemap_paths, class_name: '::Wco::SitemapPath'
  has_many :logs, inverse_of: :obj
  has_and_belongs_to_many :message_stubs, class_name: '::WcoEmail::MessageStub'
  has_and_belongs_to_many :newsvideos, class_name: '::Wco::Newsvideo'
  has_and_belongs_to_many :reports,    class_name: '::Wco::Report', inverse_of: :tags
  has_and_belongs_to_many :publishers, class_name: '::Wco::Publisher'
  has_and_belongs_to_many :videos,     class_name: '::Wco::Video'


  BOUNCE = 'bounce'
  def self.bounce
    find_or_create_by({ slug: BOUNCE })
  end

  BOUNCED = 'bounced'
  def self.bounced
    find_or_create_by({ slug: BOUNCED })
  end

  DONOTSEND = 'donotsend'
  def self.donotsend
    find_or_create_by({ slug: DONOTSEND })
  end

  def self.illustration
    find_or_create_by({ slug: 'Illustration.' })
  end

  INBOX = 'inbox'
  def self.inbox
    find_or_create_by({ slug: INBOX })
  end

  SPAM = 'spam'
  def self.spam
    find_or_create_by({ slug: SPAM })
  end

  NOT_SPAM = 'not-spam'
  def self.not_spam
    find_or_create_by({ slug: NOT_SPAM })
  end

  TRASH = 'trash'
  def self.trash
    find_or_create_by({ slug: TRASH })
  end

  REQUIRED_TAGS = %w|
    email
    inbox trash spam not-spam bounce bounced donotsend
    to-review to-review-done
    to-newsvideo to-newsvideo-done
    to-piousbox_com to-piousbox_com-done
    to-wasyaco_com to-wasyaco_com-done
    to-iron-warbler_com to-iron-warbler_com-done
|;
=begin
  Illustration.
=end

  def to_s
    if site
      "#{site} :: #{slug}"
    else
      slug
    end
  end
  def self.list
    [[nil,nil]] + all.includes(:site).order_by( slug: :asc ).map { |t| [ t.to_s, t.id.to_s ] }
  end
end
