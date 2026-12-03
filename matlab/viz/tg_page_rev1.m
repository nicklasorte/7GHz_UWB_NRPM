function tg_page_rev1(fig, headline, subhead, source, alt, stem, out_dir)
%TG_PAGE_REV1 viz_page_rev1 plus a <stem>.headline.txt file, so the paper can quote the figure's takeaway exactly.
viz_page_rev1(fig, headline, subhead, source, alt, stem, out_dir);
writelines(headline, fullfile(out_dir, stem + ".headline.txt"));
end
