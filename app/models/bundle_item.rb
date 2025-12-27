class BundleItem < ApplicationRecord
  belongs_to :bundle
  belongs_to :category
  belongs_to :size
end
