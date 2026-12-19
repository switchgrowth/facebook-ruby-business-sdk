# Upstream's codegen emits an operation on the node itself (Python's
# `endpoint='/'`) as an edge with an empty name, which does not parse. An edge
# name is also its URL segment, so a placeholder name such as `gendelete`
# requests `/{id}/gendelete`. These classes reach the node through AdObject's
# own verbs instead, so each request must go to `/{id}`.
RSpec.describe 'Requests on the node itself' do
  let(:session) { FacebookAds::Session.new(access_token: 'token') }
  let(:requests) { [] }

  before do
    allow(FacebookAds::APIRequest).to receive(:new) do |verb, path, **|
      requests << [verb, path]
      instance_double(FacebookAds::APIRequest, execute: nil)
    end
  end

  it 'deletes an AdCampaignGroup at its own path' do
    FacebookAds::AdCampaignGroup.get('123', session).destroy

    expect(requests).to eq([[:delete, '123']])
  end

  it 'reads an Adgroup at its own path' do
    FacebookAds::Adgroup.get('123', session).load!

    expect(requests).to eq([[:get, '123']])
  end

  it 'posts an IntegrityAppeal at its own path' do
    FacebookAds::IntegrityAppeal.get('123', session).save(ad_ids: [1, 2])

    expect(requests).to eq([[:post, '123']])
  end

  # Python names these node operations `gendelete`, `genget` and so on, so a
  # regen can bring them back as edges. Such an edge parses and loads, so the
  # constants spec does not catch it.
  it 'names no edge after a node-level operation' do
    FacebookAds.constants(false).each { |name| FacebookAds.const_get(name) }

    edges = ObjectSpace.each_object(Class)
      .select { |klass| klass < FacebookAds::AdObject }
      .flat_map { |klass| (klass.edge_classes || {}).keys.map { |edge| "#{klass}##{edge}" } }

    expect(edges.grep(/#gen(get|post|delete|put|head)\z/)).to be_empty
  end
end
