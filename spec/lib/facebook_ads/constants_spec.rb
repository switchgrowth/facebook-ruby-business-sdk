# Every class is an autoload, so a codegen file that does not parse or load
# fails only when something resolves it. Switch's eager loader resolves every
# constant at boot, so resolve each one here to catch a bad regen in CI.
RSpec.describe "SDK constants" do
  [FacebookAds, FacebookAds::ServerSide].each do |mod|
    mod.constants(false).each do |name|
      it "loads #{mod}::#{name}" do
        expect { mod.const_get(name) }.not_to raise_error
      end
    end
  end
end
