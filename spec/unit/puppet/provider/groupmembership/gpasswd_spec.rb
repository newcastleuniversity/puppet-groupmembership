require 'spec_helper'

describe Puppet::Type.type(:groupmembership).provider(:gpasswd) do
  let(:resource) do
    Puppet::Type.type(:groupmembership).new(
      name: 'ssl-cert',
      members: ['xrdp', 'postgres'],
      provider: provider,
    )
  end

  let(:provider) { described_class.new(name: 'ssl-cert') }

  context 'default exclusive' do
    it 'makes the call to add missing users' do
      resource[:members] = ['xrdp']
      allow(resource.provider).to receive(:execute).with(
        [
          '/usr/bin/getent',
          'group',
          'ssl-cert',
        ], failonfail: false, combine: true
      ) { 'ssl-cert:x:121:postgres,xrdp' }

      allow(resource.provider).to receive(:execute).with(
        [
          '/usr/bin/gpasswd',
          '-a',
          'xrdp',
          'ssl-cert',
        ], failonfail: false
      )

      resource.provider.members = ['xrdp']
    end
  end
  context 'exclusive true' do
    it 'makes the call to replace the group' do
      resource[:members] = ['xrdp']
      resource[:exclusive] = true
      allow(resource.provider).to receive(:execute).with(
        [
          '/usr/bin/getent',
          'group',
          'ssl-cert',
        ], failonfail: false, combine: true
      ) { 'ssl-cert:x:121:postgres,xrdp' }

      allow(resource.provider).to receive(:execute).with(
        [
          '/usr/bin/gpasswd',
          '-M',
          'xrdp',
          'ssl-cert',
        ], failonfail: false
      )

      resource.provider.members = ['xrdp']
    end
  end
end
