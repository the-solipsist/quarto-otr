-- OTR Symposium 2026 Conference Proceedings Lua filter for DOCX output.
-- Injects affiliation/email/ORCID block and KEYWORDS line per template,
-- and suppresses the date from the DOCX title block (template puts Published in footer).

if not FORMAT:match("docx") then
  return {}
end

local function str(v)
  if v == nil then return nil end
  return pandoc.utils.stringify(v)
end

function Pandoc(doc)
  local meta = doc.meta

  -- Suppress date in title block (template uses footer "Published: XXX")
  meta.date = nil

  -- Build affiliation block from Quarto's normalized by-author & by-affiliation metadata
  local aff_blocks = {}
  local by_authors = meta["by-author"]
  if by_authors and type(by_authors) == "table" then
    local formatted_authors = {}
    local seen_affs = {}
    local aff_counter = 0
    for _, a in ipairs(by_authors) do
      local name = (a.name and a.name.literal) and str(a.name.literal) or str(a.name or a)
      local nums = {}

      if a.affiliations and type(a.affiliations) == "table" then
        for aidx, af in ipairs(a.affiliations) do
          local n
          if type(af) == "table" and af.number then
            n = str(af.number)
          else
            aff_counter = aff_counter + 1
            n = tostring(aff_counter)
          end
          table.insert(nums, n)

          if not seen_affs[n] then
            seen_affs[n] = true
            local aff_parts = {}
            if type(af) == "table" then
              if af.group then table.insert(aff_parts, str(af.group)) end
              if af.department then table.insert(aff_parts, str(af.department)) end
              if af.name then table.insert(aff_parts, str(af.name)) end
              if af.city then table.insert(aff_parts, str(af.city)) end
              if af.region then table.insert(aff_parts, str(af.region)) end
              if af.country then table.insert(aff_parts, str(af.country)) end
            else
              table.insert(aff_parts, str(af))
            end
            local aff_str = table.concat(aff_parts, ", ")

            local inlines = {
              pandoc.Superscript({ pandoc.Emph({ pandoc.Str(n) }) }),
              pandoc.Space(),
              pandoc.Str(aff_str)
            }

            if aidx == 1 then
              local has_contact = (a.email ~= nil) or (a.orcid ~= nil) or (a.url ~= nil)
              if has_contact then
                table.insert(inlines, pandoc.Str(";"))
                table.insert(inlines, pandoc.Space())
              end
              if a.email then
                local em = str(a.email)
                table.insert(inlines, pandoc.Link({ pandoc.Str(em) }, "mailto:" .. em))
                if a.orcid or a.url then
                  table.insert(inlines, pandoc.Str(","))
                  table.insert(inlines, pandoc.Space())
                end
              end
              if a.orcid then
                local orcid_url = "https://orcid.org/" .. str(a.orcid)
                local icon = pandoc.Image({}, "_extensions/otr/orcid-icon.png", "", pandoc.Attr("", {}, { width = "8pt", height = "8pt" }))
                table.insert(inlines, pandoc.Link({ icon, pandoc.Str("\u{00A0}" .. orcid_url) }, orcid_url))
              elseif a.url then
                local u = str(a.url)
                table.insert(inlines, pandoc.Link({ pandoc.Str(u) }, u))
              end
            end

            table.insert(aff_blocks, pandoc.Div(
              { pandoc.Para(inlines) },
              pandoc.Attr("", {}, { ["custom-style"] = "Affiliation" })
            ))
          end
        end
      end

      local is_corr = a.attributes and a.attributes.corresponding
      local mark = table.concat(nums, ",") .. (is_corr and ",*" or "")
      if mark ~= "" then
        table.insert(formatted_authors, pandoc.Inlines({
          pandoc.Str(name),
          pandoc.Superscript({ pandoc.Str(mark) })
        }))
      else
        table.insert(formatted_authors, pandoc.Inlines({ pandoc.Str(name) }))
      end
    end
    if #formatted_authors > 0 then
      meta.author = formatted_authors
    end
  end

  -- Move abstract + keywords into body right after affiliation so order matches template:
  -- Title -> Author -> Affiliation -> ABSTRACT -> Abstract text -> KEYWORDS -> Sections
  local front = {}
  for _, b in ipairs(aff_blocks) do
    table.insert(front, b)
  end

  if meta.abstract then
    table.insert(front, pandoc.Div(
      { pandoc.Para({ pandoc.Str("ABSTRACT") }) },
      pandoc.Attr("", {}, { ["custom-style"] = "Abstract Title" })
    ))
    local atype = pandoc.utils.type(meta.abstract)
    local abs_blocks
    if atype == "Blocks" then
      abs_blocks = meta.abstract
    elseif atype == "Inlines" then
      abs_blocks = { pandoc.Para(meta.abstract) }
    else
      abs_blocks = { pandoc.Para({ pandoc.Str(str(meta.abstract)) }) }
    end
    table.insert(front, pandoc.Div(
      abs_blocks,
      pandoc.Attr("", {}, { ["custom-style"] = "Abstract" })
    ))
    meta.abstract = nil
  end

  if meta.keywords then
    local kws = {}
    if type(meta.keywords) == "table" then
      for _, k in ipairs(meta.keywords) do
        table.insert(kws, str(k))
      end
    else
      table.insert(kws, str(meta.keywords))
    end
    if #kws > 0 then
      local kw_para = pandoc.Para({
        pandoc.Strong({ pandoc.Str("KEYWORDS:") }),
        pandoc.Space(),
        pandoc.Str(table.concat(kws, "; ") .. ".")
      })
      table.insert(front, pandoc.Div({ kw_para }, pandoc.Attr("", {}, { ["custom-style"] = "Keywords" })))
    end
    meta.keywords = nil
  end

  -- Prepend front blocks to document body
  for i = #front, 1, -1 do
    table.insert(doc.blocks, 1, front[i])
  end

  return doc
end
