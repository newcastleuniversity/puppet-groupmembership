Puppet::Type.type(:groupmembership).provide(:gpasswd, parent: :getent) do
  desc "Manage a POSIX group's membership using gpasswd"
  confine kernel: [:linux]
  defaultfor kernel: [:linux]

  def members=(value)
    new_member_list = value.sort.join(',')
    if resource[:exclusive]
      Puppet.debug("Setting membership on #{resource[:name]} to #{new_member_list}")
      execute(['/usr/bin/gpasswd', '-M', new_member_list, resource[:name]], failonfail: false)
    else
      value.each do |member|
        unless members.include?(member) # members is from the parent class
          # At this point, I gave up trying to make this resource not claim to have added a user to a
          # group when in fact it has done nothing.  It will spit notices into your reports and refresh
          # any resources that it refreshes, whether it has nooped or otherwise.
          # I ended up using a fact script with a conditional to wrap
          #   groupmembership { 'ssl-cert':
          #     members => ['example'],
          #     notify  => Service['example'],
          #   }
          # in because I was so sick of the service reloading every four hours, but I need the notify
          # for onboarding the service.
          Puppet.debug("Adding #{member} to #{resource[:name]}")
          execute(['/usr/bin/gpasswd', '-a', member, resource[:name]], failonfail: false)
        end
      end
    end
  end
end
