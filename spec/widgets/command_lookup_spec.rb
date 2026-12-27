describe 'command lookup widgets' do
  %w[run-help which-command].each do |widget|
    context "with #{widget}" do
      let(:before_sourcing) do
        -> do
          session.run_command("unalias #{widget} 2>/dev/null")
          session.run_command("function #{widget} { print -r -- \"argument=$1\"; }")
          session.run_command("bindkey \"^Xh\" #{widget}")
        end
      end

      it 'clears the suggestion before displaying the lookup command' do
        with_history('git status') do
          session.send_string('git st')
          wait_for { session.content }.to end_with('git status')

          session.send_keys('C-x', 'h')
          wait_for { session.content }.to end_with("#{widget} git\nargument=git\ngit st")
        end
      end
    end
  end
end
