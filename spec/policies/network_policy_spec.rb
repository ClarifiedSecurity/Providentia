# frozen_string_literal: true

require 'rails_helper'

RSpec.describe NetworkPolicy, type: :policy do
  let(:user) { create :user }
  let(:record) { create :network }
  let(:context) { { user: } }

  describe_rule :index? do
    failed

    failed 'with non-related environment access' do
      before { create(:role_binding, user_email: user.email, role: :environment_admin, environment: create(:environment)) }
    end

    succeed 'with environment access role' do
      before { create(:role_binding, user_email: user.email, role: :environment_member, environment: record.environment) }
    end

    succeed 'with environment net dev role' do
      before { create(:role_binding, user_email: user.email, role: :environment_net_dev, environment: record.environment) }
    end

    succeed 'with environment service dev role' do
      before { create(:role_binding, user_email: user.email, role: :environment_service_dev, environment: record.environment) }
    end

    succeed 'with environment admin role' do
      before { create(:role_binding, user_email: user.email, role: :environment_admin, environment: record.environment) }
    end

    succeed 'with super_admin' do
      before { user.resources << UserPermissions::SUPERADMIN_ACCESS }
    end
  end

  describe_rule :show? do
    failed

    failed 'with non-related environment access' do
      before { create(:role_binding, user_email: user.email, role: :environment_admin, environment: create(:environment)) }
    end

    context 'public' do
      before { record.visibility = :public }

      succeed 'with environment access role' do
        before { create(:role_binding, user_email: user.email, role: :environment_member, environment: record.environment) }
      end

      succeed 'with environment net dev role' do
        before { create(:role_binding, user_email: user.email, role: :environment_net_dev, environment: record.environment) }
      end

      succeed 'with environment service dev role' do
        before { create(:role_binding, user_email: user.email, role: :environment_service_dev, environment: record.environment) }
      end

      succeed 'with environment admin role' do
        before { create(:role_binding, user_email: user.email, role: :environment_admin, environment: record.environment) }
      end

      succeed 'with actor member role' do
        before { create(:role_binding, user_email: user.email, role: :actor_readonly, environment: record.environment, actor: record.actor) }
      end

      succeed 'with actor developer role' do
        before { create(:role_binding, user_email: user.email, role: :actor_dev, environment: record.environment, actor: record.actor) }
      end

      succeed 'with super_admin' do
        before { user.resources << UserPermissions::SUPERADMIN_ACCESS }
      end
    end

    context 'actor_only' do
      before { record.visibility = :actor_only }

      failed 'with environment access role' do
        before { create(:role_binding, user_email: user.email, role: :environment_member, environment: record.environment) }
      end

      succeed 'with environment net dev role' do
        before { create(:role_binding, user_email: user.email, role: :environment_net_dev, environment: record.environment) }
      end

      succeed 'with environment service dev role' do
        before { create(:role_binding, user_email: user.email, role: :environment_service_dev, environment: record.environment) }
      end

      succeed 'with environment admin role' do
        before { create(:role_binding, user_email: user.email, role: :environment_admin, environment: record.environment) }
      end

      succeed 'with actor member role' do
        before { create(:role_binding, user_email: user.email, role: :actor_readonly, environment: record.environment, actor: record.actor) }
      end

      succeed 'with actor developer role' do
        before { create(:role_binding, user_email: user.email, role: :actor_dev, environment: record.environment, actor: record.actor) }
      end

      succeed 'with super_admin' do
        before { user.resources << UserPermissions::SUPERADMIN_ACCESS }
      end
    end
  end

  describe_rule :update? do
    failed

    failed 'with non-related environment access' do
      before { create(:role_binding, user_email: user.email, role: :environment_admin, environment: create(:environment)) }
    end

    context 'public' do
      before { record.visibility = :public }

      failed 'with environment access role' do
        before { create(:role_binding, user_email: user.email, role: :environment_member, environment: record.environment) }
      end

      succeed 'with environment net dev role' do
        before { create(:role_binding, user_email: user.email, role: :environment_net_dev, environment: record.environment) }
      end

      failed 'with environment service dev role' do
        before { create(:role_binding, user_email: user.email, role: :environment_service_dev, environment: record.environment) }
      end

      succeed 'with environment admin role' do
        before { create(:role_binding, user_email: user.email, role: :environment_admin, environment: record.environment) }
      end

      failed 'with actor member role' do
        before { create(:role_binding, user_email: user.email, role: :actor_readonly, environment: record.environment, actor: record.actor) }
      end

      failed 'with actor developer role' do
        before { create(:role_binding, user_email: user.email, role: :actor_dev, environment: record.environment, actor: record.actor) }
      end

      succeed 'with super_admin' do
        before { user.resources << UserPermissions::SUPERADMIN_ACCESS }
      end
    end

    context 'actor_only' do
      before { record.visibility = :actor_only }

      failed 'with environment access role' do
        before { create(:role_binding, user_email: user.email, role: :environment_member, environment: record.environment) }
      end

      succeed 'with environment net dev role' do
        before { create(:role_binding, user_email: user.email, role: :environment_net_dev, environment: record.environment) }
      end

      failed 'with environment service dev role' do
        before { create(:role_binding, user_email: user.email, role: :environment_service_dev, environment: record.environment) }
      end

      succeed 'with environment admin role' do
        before { create(:role_binding, user_email: user.email, role: :environment_admin, environment: record.environment) }
      end

      failed 'with actor member role' do
        before { create(:role_binding, user_email: user.email, role: :actor_readonly, environment: record.environment, actor: record.actor) }
      end

      failed 'with actor developer role' do
        before { create(:role_binding, user_email: user.email, role: :actor_dev, environment: record.environment, actor: record.actor) }
      end

      succeed 'with super_admin' do
        before { user.resources << UserPermissions::SUPERADMIN_ACCESS }
      end
    end
  end
end
