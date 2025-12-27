# app/controllers/headquarters/audit_logs_controller.rb
module Headquarters
  class AuditLogsController < ApplicationController
    skip_before_action :set_tenant

    def index
      @versions = PaperTrail::Version.includes(:item).order(created_at: :desc).limit(200)
    end
  end
end