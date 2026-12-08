describe 'when POSIX_IDENTIFIERS is set' do
  let(:options) { ['setopt POSIX_IDENTIFIERS'] }

  it 'displays and accepts a history suggestion' do
    with_history('echo status') do
      session.send_string('echo st')
      wait_for { session.content }.to eq('echo status')

      session.send_keys('Right', 'Enter')
      wait_for { session.content }.to eq("echo status\nstatus")
    end
  end
end
