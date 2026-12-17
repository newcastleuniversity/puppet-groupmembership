require 'spec_helper'
require 'puppet'

describe Puppet::Type.type(:groupmembership) do
  context 'no optional params' do
    let(:resource) do
      Puppet::Type.type(:groupmembership).new(
        name: 'wheel',
        members: ['root'],
      )
    end

    it { expect(resource[:exclusive]).to be false }
    it { expect(resource[:members]).to eq ['root'] }
  end
  context 'exclusive is true' do
    let(:resource) do
      Puppet::Type.type(:groupmembership).new(
        name: 'wheel',
        members: ['root'],
        exclusive: true,
      )
    end

    it { expect(resource[:exclusive]).to be true }
    it { expect(resource[:members]).to eq ['root'] }
  end
end
