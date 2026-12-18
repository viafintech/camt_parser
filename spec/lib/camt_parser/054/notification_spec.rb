require 'spec_helper'

RSpec.describe CamtParser::Format054::Notification do
  let(:camt)          { CamtParser::File.parse('spec/fixtures/054/valid_example.xml') }
  let(:notifications) { camt.notifications }
  let(:ex_ntfcn)      { camt.notifications[0] }

  specify { expect(notifications).to all(be_kind_of(described_class)) }
  specify { expect(ex_ntfcn.identification).to eq("20160410375204000131032") }
  specify { expect(ex_ntfcn.generation_date).to be_kind_of(Time) }
  specify { expect(ex_ntfcn.from_date_time).to be_kind_of(Time) }
  specify { expect(ex_ntfcn.to_date_time).to be_kind_of(Time) }
  specify { expect(ex_ntfcn.account).to be_kind_of(CamtParser::Account) }
  specify { expect(ex_ntfcn.entries).to be_kind_of(Array) }
  specify { expect(ex_ntfcn.xml_data).to_not be_nil }

  context 'version 8' do
    let(:camt)     { CamtParser::File.parse('spec/fixtures/054/valid_example_v8.xml') }
    let(:ex_ntry)  { ex_ntfcn.entries[0] }
    let(:qr_tx)    { ex_ntry.transactions[0] }
    let(:ustrd_tx) { ex_ntry.transactions[1] }

    specify { expect(notifications).to all(be_kind_of(described_class)) }
    specify { expect(ex_ntfcn.identification).to eq("N20251105000001-1") }
    specify { expect(ex_ntfcn.account.iban).to eq("CH9300762011623852957") }
    specify { expect(ex_ntry.amount).to eq(BigDecimal("1250.40")) }
    specify { expect(ex_ntry.booking_date).to eq(Date.new(2025, 11, 4)) }
    specify { expect(ex_ntry.transactions.size).to eq(2) }

    specify { expect(qr_tx.amount).to eq(BigDecimal("1000.00")) }
    specify { expect(qr_tx.name).to eq("Anna Muster") }
    specify { expect(qr_tx.iban).to eq("CH5604835012345678009") }
    specify { expect(qr_tx.creditor_reference).to eq("210000000003139471430009017") }
    specify { expect(qr_tx.end_to_end_reference).to eq("E2E-2025-0001") }

    specify { expect(ustrd_tx.name).to eq("Beat Beispiel") }
    specify { expect(ustrd_tx.remittance_information).to eq("Rechnung 2025-117") }
  end
end
