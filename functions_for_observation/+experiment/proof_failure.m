function status=proof_failure(detail,stage)
    % Unknown exceptions and environmental failures may be retried.
    status='EXECUTION_ERROR';
    if ~isfield(detail,'identifier'), detail.identifier=''; end
    if experiment.is_interruption(detail)
        status='INTERRUPTED';
        return;
    end
    if strcmp(stage,'GENERATION')
        if isfield(detail,'status')&&strcmp(detail.status,'NOT_ESTABLISHED_NON_SCHUR_OR_INCONCLUSIVE')
            status='NOT_SCHUR';
            return;
        end
        named={'certification:Candidate','certification:Stein','certification:Hessian', ...
            'certification:Stored','certification:Flow','certification:CommonDomain'};
        gates={'candidate','local_bounds','stored_bounds','bridge','domains','held_exact','finish'};
        if ismember(detail.identifier,named)||asserted_in(detail,gates)
            status='CERTIFICATE_FAILED';
        end
    elseif strcmp(stage,'VERIFICATION')
        if ismember(detail.identifier,{'experiment:ReviewRejected','certification:ReviewBridge'})|| ...
                asserted_in(detail,{'independent_verify','review_held','review_origin'})
            status='VERIFICATION_FAILED';
        end
    end
end

function yes=asserted_in(detail,functions)
    yes=false;
    if strcmp(detail.identifier,'MATLAB:assertion:failed')&&isfield(detail,'stack')&&~isempty(detail.stack)
        parent=fullfile(portable.root,'functions_for_certificate','+certification');
        source=detail.stack(1).file;
        yes=any(strcmp(source,fullfile(parent,strcat(functions,'.m'))));
    end
end
