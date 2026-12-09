# frozen_string_literal: true

# This will guess the User class
FactoryBot.define do
  factory :domain_binding do
    name { Faker::Internet.domain_word }

    network
    domain
  end

  factory :domain do
    name { Faker::Internet.domain_name }

    environment
  end

  factory :role_binding do
    environment { nil }
    actor { nil }
    role { 1 }
    user_email { 'MyString' }
    user_resource { 'MyString' }
  end

  factory :actor_number_config do
    actor
    config_map { {} }
    name { 'MyString' }
    matcher { [] }
  end

  factory :customization_spec do
    virtual_machine
    user
    mode { 'host' }
    sequence(:name) { |n| "CoolSpec#{n}" }
    role_name { 'MyString' }
    description { 'MyText' }
  end

  factory :capability do
    sequence(:name) { |n| "Capability #{n}" }
    sequence(:slug) { |n| "capability#{n}" }
    actors { [environment.actors.sample] }
    environment
  end

  factory :address do
    network_interface
    mode { 1 }
    offset { 'MyString' }
    dns_enabled { false }
  end

  factory :address_pool do
    name { 'Pool' }
    network
    network_address { '1.2.3.0/24' }
  end

  factory :environment do
    name { 'Crocked Fields' }
    abbreviation { Faker::Alphanumeric.alpha(number: 5) }
    actors { build_list(:actor, 2, environment: instance) }
  end

  factory :virtual_machine do
    sequence(:name) { |n| "CoolTarget#{n}" }
    association :system_owner, factory: :user
    actor
    operating_system
    environment
  end

  factory :operating_system do
    name { Faker::Computer.os }
    cloud_id { name.to_url + rand(999).to_s }

    cpu { 2 }
    ram { 4 }
    primary_disk_size { 20 }
  end

  factory :actor do
    name { Faker::Company.department }
    abbreviation { name.dasherize }
    environment

    trait :numbered do
      number { 3 }
    end

    trait :numbered_2 do
      number { 2 }
    end
  end

  factory :network do
    name { Faker::Internet.domain_name }
    abbreviation { Faker::Alphanumeric.alpha(number: 5) }
    actor { environment.actors.sample }
    domain_bindings { [build(:domain_binding, network: instance)] }
    environment
  end

  factory :network_interface do
    network
    virtual_machine
  end

  factory :user do
    email { Faker::Internet.email }
    resources { [UserPermissions::BASIC_ACCESS] }
  end

  factory :api_token do
    user
  end

  factory :service do
    environment
    name { 'Some service' }
  end

  factory :service_subject do
    service
  end

  factory :check do
    service
  end

  factory :instance_metadatum do
    customization_spec { nil }
    instance { 'MyString' }
    metadata { '' }
  end

  factory :credential do
    credential_set

    name { Faker::Name.name }
    password { Faker::Internet.password }
  end

  factory :credential_set do
    environment
    name { 'MyString' }
  end

  factory :credential_binding do
    credential_set { nil }
    customization_spec { nil }
  end
end
