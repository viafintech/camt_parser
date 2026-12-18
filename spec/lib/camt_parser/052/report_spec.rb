require 'spec_helper'

RSpec.describe CamtParser::Format052::Report do
  let(:camt)    { CamtParser::File.parse('spec/fixtures/052/valid_example.xml') }
  let(:reports) { camt.reports }
  let(:ex_rpt)  { camt.reports[0] }

  specify { expect(reports).to all(be_kind_of(described_class)) }
  specify { expect(ex_rpt.identification).to eq("0352C5220131227110203") }
  specify { expect(ex_rpt.generation_date).to be_kind_of(Time) }
  specify { expect(ex_rpt.account).to be_kind_of(CamtParser::Account) }
  specify { expect(ex_rpt.entries).to be_kind_of(Array) }

  specify { expect(ex_rpt.opening_balance).to be_kind_of(CamtParser::AccountBalance) }
  specify { expect(ex_rpt.closing_balance).to be_kind_of(CamtParser::AccountBalance) }

  specify { expect(ex_rpt.identification).to eq("0352C5220131227110203") }

  specify { expect(ex_rpt.from_date_time).to be_nil }
  specify { expect(ex_rpt.to_date_time).to be_nil }

  context 'Rpt/FrToDt' do
    let(:camt) { CamtParser::File.parse('spec/fixtures/052/valid_example_with_dates.xml') }

    specify { expect(ex_rpt.from_date_time).to be_kind_of(Time) }
    specify { expect(ex_rpt.from_date_time).to eq(Time.new(2013, 1, 1, 0, 0, 0)) }

    specify { expect(ex_rpt.to_date_time).to be_kind_of(Time) }
    specify { expect(ex_rpt.to_date_time).to eq(Time.new(2019, 8, 9, 0, 0, 0)) }
  end

  specify { expect(camt.xml_data).to_not be_nil }

  %w[v4 v8].each do |version|
    context "version #{version[1..]}" do
      let(:camt)    { CamtParser::File.parse("spec/fixtures/052/valid_example_#{version}.xml") }
      let(:ex_ntry) { ex_rpt.entries[0] }
      let(:ex_tx)   { ex_ntry.transactions[0] }

      specify { expect(reports).to all(be_kind_of(described_class)) }
      specify { expect(ex_rpt.identification).to eq("R20251105101500-1") }
      specify { expect(ex_rpt.account.iban).to eq("CH9300762011623852957") }
      specify { expect(ex_rpt.opening_balance.amount).to eq(BigDecimal("5000.00")) }
      specify { expect(ex_rpt.closing_balance.amount).to eq(BigDecimal("4897.00")) }
      specify { expect(ex_ntry.amount).to eq(BigDecimal("103.00")) }
      specify { expect(ex_ntry).to be_debit }
      specify { expect(ex_tx.name).to eq("Beispiel Software GmbH") }
      specify { expect(ex_tx.iban).to eq("CH3908704016075473007") }
      specify { expect(ex_tx.end_to_end_reference).to eq("E2E-2025-0002") }
    end
  end
end
