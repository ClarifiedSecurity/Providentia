# frozen_string_literal: true

require 'rails_helper'

RSpec.describe EnvironmentPolicy, type: :policy do
  let(:record) { create(:environment) }
  let(:user) { build(:user) }
  let(:context) { { user: } }

  describe_rule :index? do
    succeed
  end

  describe_rule :show? do
    failed

    failed 'with non-related environment access' do
      before { create(:role_binding, user_email: user.email, role: :environment_admin, environment: create(:environment)) }
    end

    succeed 'with environment access role' do
      before { create(:role_binding, user_email: user.email, role: :environment_member, environment: record) }
    end

    succeed 'with environment net dev role' do
      before { create(:role_binding, user_email: user.email, role: :environment_net_dev, environment: record) }
    end

    succeed 'with environment service dev role' do
      before { create(:role_binding, user_email: user.email, role: :environment_service_dev, environment: record) }
    end

    succeed 'with environment admin role' do
      before { create(:role_binding, user_email: user.email, role: :environment_admin, environment: record) }
    end

    succeed 'with super_admin' do
      before { user.resources << UserPermissions::SUPERADMIN_ACCESS }
    end
  end

  describe_rule :create? do
    failed

    succeed 'when user is super_admin' do
      before { user.resources << UserPermissions::SUPERADMIN_ACCESS }
    end
  end

  describe_rule :update? do
    failed

    failed 'with non-related environment access' do
      before { create(:role_binding, user_email: user.email, role: :environment_admin, environment: create(:environment)) }
    end

    failed 'with environment access role' do
      before { create(:role_binding, user_email: user.email, role: :environment_member, environment: record) }
    end

    failed 'with environment net dev role' do
      before { create(:role_binding, user_email: user.email, role: :environment_net_dev, environment: record) }
    end

    failed 'with environment service dev role' do
      before { create(:role_binding, user_email: user.email, role: :environment_service_dev, environment: record) }
    end

    succeed 'with environment admin role' do
      before { create(:role_binding, user_email: user.email, role: :environment_admin, environment: record) }
    end

    succeed 'with super_admin' do
      before { user.resources << UserPermissions::SUPERADMIN_ACCESS }
    end
  end

  describe_rule :destroy? do
    failed
  end
end
