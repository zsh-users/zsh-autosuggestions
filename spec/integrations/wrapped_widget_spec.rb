describe 'a wrapped widget' do
  let(:widget) { 'backward-delete-char' }

  context 'initialized before sourcing the plugin' do
    let(:before_sourcing) do
      -> do
        session.
          run_command("_orig_#{widget}() { zle .#{widget} }").
          run_command("zle -N orig-#{widget} _orig_#{widget}").
          run_command("#{widget}-magic() { zle orig-#{widget}; BUFFER+=b }").
          run_command("zle -N #{widget} #{widget}-magic")
      end
    end

    it 'executes the custom behavior and the built-in behavior' do
      with_history('foobar', 'foodar') do
        session.send_string('food').send_keys('C-h')
        wait_for { session.content }.to eq('foobar')
      end
    end
  end

  context 'initialized after sourcing the plugin' do
    before do
      session.
        run_command("zle -N orig-#{widget} ${widgets[#{widget}]#*:}").
        run_command("#{widget}-magic() { zle orig-#{widget}; BUFFER+=b }").
        run_command("zle -N #{widget} #{widget}-magic").
        clear_screen
    end

    it 'executes the custom behavior and the built-in behavior' do
      with_history('foobar', 'foodar') do
        session.send_string('food').send_keys('C-h')
        wait_for { session.content }.to eq('foobar')
      end
    end
  end
end

describe 'a wrapped built-in widget with arguments' do
  let(:before_sourcing) do
    -> do
      session.
        run_command('bindkey -e').
        run_command('copy-argument() { zle copy-region-as-kill -- "hello world"; BUFFER=$CUTBUFFER; CURSOR=${#BUFFER} }').
        run_command('zle -N copy-argument').
        run_command('bindkey "^G" copy-argument')
    end
  end

  it 'forwards the explicit argument rather than copying the selected region' do
    session.send_string('echo abc def').send_keys('C-g')
    wait_for { session.content }.to eq('hello world')
  end
end
